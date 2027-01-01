import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import '../services/landmark_service.dart';
import '../providers/isyaratku_provider.dart';
import '../../../constants/app_colors.dart';
import '../../../widgets/teman_loading.dart';
import '../../../widgets/teman_message.dart';

class CameraPreviewBox extends StatefulWidget {
  /// Callback yang dipanggil setiap kali MediaPipe berhasil mengekstrak 63 landmark.
  /// Jika null, frame tidak akan diproses (hanya preview).
  final void Function(List<double> landmarks)? onLandmarksDetected;

  /// Angka teknis tambahan (kecepatan, FPS). Tampil setelah tombol info ditekan.
  final Widget? technicalInfo;

  const CameraPreviewBox({
    super.key,
    this.onLandmarksDetected,
    this.technicalInfo,
  });

  @override
  State<CameraPreviewBox> createState() => _CameraPreviewBoxState();
}

class _CameraPreviewBoxState extends State<CameraPreviewBox> {
  final LandmarkService _landmarkService = LandmarkService();
  late final AppLifecycleListener _lifecycle;

  /// Terisi hanya selama kamera menyala.
  CameraController? _controller;
  Future<void> _closing = Future.value();
  bool _isOpening = false;
  bool _inBackground = false;
  String? _problem;

  bool _isProcessingFrame = false;
  List<double>? _latestLandmarks;
  bool _showTechnicalInfo = false;

  @override
  void initState() {
    super.initState();
    // Kamera dilepas saat aplikasi ditinggalkan, lalu dinyalakan lagi saat
    // kembali. Dialog izin tidak memicu `onPause`, jadi tidak mengganggu.
    _lifecycle = AppLifecycleListener(
      onPause: () {
        _inBackground = true;
        _closeCamera();
      },
      onResume: () {
        if (!_inBackground) return;
        _inBackground = false;
        _openCamera();
      },
    );
    _openCamera();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    final controller = _controller;
    if (controller != null) _release(controller);
    super.dispose();
  }

  Future<void> _openCamera() async {
    if (_isOpening || _controller != null) return;
    _isOpening = true;
    if (_problem != null) setState(() => _problem = null);

    CameraController? controller;
    String? problem;
    try {
      await _closing;
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        problem = 'Kamera tidak ditemukan di HP ini.';
      } else {
        // Gunakan kamera depan jika ada, jika tidak gunakan kamera pertama
        final camera = cameras.firstWhere(
          (cam) => cam.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        );
        controller = CameraController(
          camera,
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.yuv420,
        );
        await controller.initialize();
      }
    } catch (e) {
      debugPrint("Error initializing camera: $e");
      problem = e is CameraException && e.code.startsWith('CameraAccess')
          ? 'Izinkan Teman Bicara memakai kamera di pengaturan HP, lalu coba '
              'lagi.'
          : 'Tutup aplikasi lain yang memakai kamera, lalu coba lagi.';
    }
    _isOpening = false;

    // Layar ditutup atau aplikasi ditinggalkan selagi kamera dibuka.
    if (!mounted || _inBackground || problem != null) {
      if (controller != null) _closing = _release(controller);
      if (mounted) setState(() => _problem = problem);
      return;
    }
    setState(() => _controller = controller);
    // Mulai streaming frame ke pipeline MediaPipe → TFLite
    _startImageStream(controller!);
  }

  void _closeCamera() {
    final controller = _controller;
    if (controller == null) return;
    setState(() {
      _controller = null;
      _latestLandmarks = null;
    });
    _closing = _release(controller);
  }

  Future<void> _release(CameraController controller) async {
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (_) {
      // Sudah berhenti.
    }
    try {
      await controller.dispose();
    } catch (e) {
      debugPrint("Error closing camera: $e");
    }
  }

  /// Memulai image stream dari kamera.
  /// Setiap frame akan dikirim ke LandmarkService (MediaPipe Hands)
  /// untuk diekstrak menjadi 63 landmark, lalu diteruskan ke callback.
  void _startImageStream(CameraController controller) {
    controller.startImageStream((CameraImage image) async {
      final startTime = DateTime.now();

      // Hitung FPS Kamera Murni (sebelum frame dibuang)
      if (mounted) {
        context.read<IsyaratKuProvider>().incrementCameraFrame();
      }

      // Proteksi: Pastikan frame sebelumnya sudah selesai diproses
      // agar tidak terjadi multiple processing yang bertumpuk
      if (_isProcessingFrame) return;
      _isProcessingFrame = true;

      try {
        // Kirim frame ke MediaPipe Hands beserta orientasi rotasi kamera HP
        final landmarks = await _landmarkService.processImage(
          image,
          controller.description.sensorOrientation,
        );

        // Frame terakhir dari kamera yang sudah dilepas.
        if (!mounted || _controller != controller) return;

        // Update state untuk menggambar kerangka tangan
        setState(() {
          _latestLandmarks = landmarks;
        });

        // Jika landmark berhasil dideteksi (21 titik × 3 = 63 koordinat),
        // kirim hasilnya ke callback agar diproses oleh GestureRecognitionService
        if (landmarks != null && widget.onLandmarksDetected != null) {
          widget.onLandmarksDetected!(landmarks);

          final latencyMs =
              DateTime.now().difference(startTime).inMilliseconds;
          context.read<IsyaratKuProvider>().updateEndToEndLatency(latencyMs);

          // Print ke Terminal (Opsi 2)
          debugPrint("[LOG] Proses satu frame memakan waktu: $latencyMs ms");
        }
      } catch (e) {
        debugPrint("[CameraPreview] ❌ Error processing frame: $e");
      } finally {
        // Lepaskan flag agar frame berikutnya bisa diproses
        _isProcessingFrame = false;
      }
    }).catchError((Object e) {
      debugPrint("[CameraPreview] ❌ Stream kamera gagal: $e");
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.primarySoft,
        borderRadius: BorderRadius.circular(26),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.primary, width: 4),
      ),
      clipBehavior: Clip.antiAlias,
      child: controller == null
          ? ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 320),
              child: _problem == null
                  ? const TemanLoading(label: 'Menyalakan kamera…')
                  : TemanMessage(
                      mood: MaskotMood.cemas,
                      title: 'Kamera belum menyala',
                      body: _problem,
                      actionLabel: 'Coba lagi',
                      onAction: _openCamera,
                    ),
            )
          : Stack(
              children: [
                CameraFrame(
                  // Sensor melapor dalam posisi mendatar; HP dipegang tegak.
                  aspectRatio: 1 / controller.value.aspectRatio,
                  child: CameraPreview(
                    controller,
                    // Digambar tepat di atas gambar kamera, jadi kerangkanya
                    // tetap menempel di tangan saat tepinya terpotong.
                    child: _latestLandmarks == null
                        ? null
                        : CustomPaint(
                            painter: HandLandmarkerPainter(
                              _latestLandmarks!,
                              isFrontCamera: controller.description
                                      .lensDirection ==
                                  CameraLensDirection.front,
                            ),
                          ),
                  ),
                ),
                if (!_landmarkService.isMediaPipeReady)
                  Positioned(
                    left: 16,
                    right: 72,
                    top: 16,
                    child: _badge(const Text(
                      'Pendeteksi tangan belum jalan. Tutup aplikasi, lalu '
                      'buka lagi.',
                    )),
                  )
                else if (_showTechnicalInfo)
                  Positioned(
                    left: 16,
                    right: 72,
                    top: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        _badge(Text(_landmarkService.statusText)),
                        if (widget.technicalInfo != null)
                          _badge(widget.technicalInfo!),
                      ],
                    ),
                  ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton(
                    tooltip: _showTechnicalInfo
                        ? 'Sembunyikan info teknis'
                        : 'Info teknis',
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0x8C2A2238),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => setState(
                      () => _showTechnicalInfo = !_showTechnicalInfo,
                    ),
                    icon: Icon(
                      _showTechnicalInfo
                          ? Icons.close_rounded
                          : Icons.speed_rounded,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _badge(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xCC2A2238),
          borderRadius: BorderRadius.circular(14),
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          child: child,
        ),
      );
}

/// Bingkai kamera selebar layar yang tidak pernah menggepengkan gambar.
///
/// Tingginya mengikuti [aspectRatio] (lebar : tinggi) gambar. Bila melebihi
/// [maxHeightFactor] tinggi layar, tepi atas dan bawahnya dipotong supaya huruf
/// yang terdeteksi tetap dekat.
class CameraFrame extends StatelessWidget {
  final double aspectRatio;
  final Widget child;

  const CameraFrame({
    super.key,
    required this.aspectRatio,
    required this.child,
  });

  static const maxHeightFactor = 0.6;

  @override
  Widget build(BuildContext context) {
    final limit = MediaQuery.sizeOf(context).height * maxHeightFactor;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width / aspectRatio;
        return SizedBox(
          width: width,
          height: min(height, limit),
          child: ClipRect(
            child: OverflowBox(
              minHeight: height,
              maxHeight: height,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Painter untuk menggambar kerangka tangan (seperti MediaPipe Studio)
/// Mendukung 1 tangan (63 nilai) untuk SIBI dan 2 tangan (126 nilai) untuk BISINDO.
class HandLandmarkerPainter extends CustomPainter {
  final List<double> landmarks; // 63 nilai (1 tangan) atau 126 nilai (2 tangan)
  final bool isFrontCamera;

  HandLandmarkerPainter(this.landmarks, {this.isFrontCamera = true});

  /// Sambungan kerangka MediaPipe (Connections) untuk 1 tangan
  static const List<List<int>> _connections = [
    // Ibu Jari (Thumb)
    [0, 1], [1, 2], [2, 3], [3, 4],
    // Telunjuk (Index)
    [0, 5], [5, 6], [6, 7], [7, 8],
    // Tengah (Middle)
    [5, 9], [9, 10], [10, 11], [11, 12],
    // Manis (Ring)
    [9, 13], [13, 14], [14, 15], [15, 16],
    // Kelingking (Pinky)
    [13, 17], [0, 17], [17, 18], [18, 19], [19, 20],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Tentukan jumlah tangan berdasarkan panjang data
    final int numHands;
    if (landmarks.length == 63) {
      numHands = 1;
    } else if (landmarks.length == 126) {
      numHands = 2;
    } else {
      return; // Data tidak valid, skip
    }

    // Warna untuk tangan pertama (hijau + merah)
    final paintPoint1 = Paint()
      ..color = Colors.greenAccent
      ..style = PaintingStyle.fill;
    final paintLine1 = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    // Warna untuk tangan kedua (cyan + biru) — hanya untuk BISINDO
    final paintPoint2 = Paint()
      ..color = Colors.cyanAccent
      ..style = PaintingStyle.fill;
    final paintLine2 = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int h = 0; h < numHands; h++) {
      final int offset = h * 63; // Tangan ke-2 mulai dari index 63

      // Cek apakah tangan ini valid (bukan padding 0.0)
      // Jika semua 63 nilai = 0.0, skip menggambar tangan ini
      bool allZero = true;
      for (int i = offset; i < offset + 63; i++) {
        if (landmarks[i] != 0.0) {
          allZero = false;
          break;
        }
      }
      if (allZero) continue;

      // Pilih warna berdasarkan tangan ke berapa
      final paintPoint = h == 0 ? paintPoint1 : paintPoint2;
      final paintLine = h == 0 ? paintLine1 : paintLine2;

      // Ekstrak 21 titik (x, y) menjadi offset yang disesuaikan dengan ukuran layar
      List<Offset> points = [];
      for (int i = 0; i < 21; i++) {
        // Koordinat sudah disesuaikan agar formatnya konsisten:
        // - SIBI: ditransformasi dari portrait ke landscape (lm.y, 1-lm.x)
        // - BISINDO: diambil mentah dari sensor landscape (rotasi=0)
        // Keduanya menghasilkan ruang koordinat yang sama untuk PAINTER.
        double x = landmarks[offset + i * 3];
        double y = landmarks[offset + i * 3 + 1];

        // Jika kamera depan, mirror sumbu X
        if (isFrontCamera) {
          x = 1.0 - x;
        }

        points.add(Offset(x * size.width, y * size.height));
      }

      // Gambar Garis
      for (var conn in _connections) {
        canvas.drawLine(points[conn[0]], points[conn[1]], paintLine);
      }

      // Gambar Titik
      for (var point in points) {
        canvas.drawCircle(point, 4, paintPoint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant HandLandmarkerPainter oldDelegate) {
    return oldDelegate.landmarks != landmarks;
  }
}

