import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:speech_to_text/speech_recognition_result.dart';
import '../services/riwayat_service.dart';
import '../widgets/riwayat_save_feedback.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_maskot.dart';

class CaptionkuScreen extends StatefulWidget {
  const CaptionkuScreen({super.key});

  @override
  State<CaptionkuScreen> createState() => _CaptionkuScreenState();
}

class _CaptionkuScreenState extends State<CaptionkuScreen>
    with SingleTickerProviderStateMixin {
  // ── STT ──
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;

  // Buffer teks
  String _partialText = '';
  String _finalText = '';
  bool _isSaving = false;

  // Timer durasi
  Timer? _timer;
  int _elapsedSeconds = 0;

  // Animasi pulse ring
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    _speech.cancel();
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  // ── INIT STT ──
  Future<void> _initSpeech() async {
    try {
      _speechAvailable = await _speech.initialize(
        onStatus: _onStatus,
        onError: (error) {
          debugPrint('STT Error: ${error.errorMsg}');
          // Abaikan error jika user sedang diam atau tidak ada kecocokan
          if (error.errorMsg == 'error_no_match' || error.errorMsg == 'error_speech_timeout') {
            return;
          }
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Suara belum bisa ditangkap. Periksa internet '
                    'dan mikrofon, lalu coba lagi.'),
              ),
            );
          }
          if (_isListening && mounted) {
            _stopListening();
          }
        },
      );
    } catch (e) {
      debugPrint('Gagal init STT: $e');
    }
    if (mounted) setState(() {});
  }

  void _onStatus(String status) {
    // Auto-restart jika engine berhenti sementara user masih listening
    if ((status == 'done' || status == 'notListening') &&
        _isListening &&
        mounted) {
      
      // Amankan teks parsial terakhir ke teks final sebelum sesi baru
      if (_partialText.isNotEmpty) {
        setState(() {
          _finalText += _finalText.isEmpty ? _partialText : ' $_partialText';
          _partialText = '';
        });
      }

      Future.delayed(const Duration(milliseconds: 300), () {
        if (_isListening && mounted) _listenInternal();
      });
    }
  }

  // ── START / STOP ──
  void _startListening() async {
    if (!_speechAvailable) {
      await _initSpeech();
      if (!_speechAvailable) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mikrofon belum bisa dipakai. Izinkan mikrofon di '
                'pengaturan HP, lalu coba lagi.'),
          ),
        );
        return;
      }
    }
    if (!mounted) return;
    setState(() {
      _isListening = true;
      _partialText = '';
      _finalText = '';
      _elapsedSeconds = 0;
    });
    _pulseController.repeat();
    _startTimer();
    _listenInternal();
  }

  void _listenInternal() {
    if (!_speechAvailable || !_isListening) return;
    _speech.listen(
      onResult: _onResult,
      listenOptions: stt.SpeechListenOptions(
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 10), // Diperpanjang menjadi 10 detik agar tidak mudah terputus saat diam
        localeId: 'id-ID',
      ),
    );
  }

  void _onResult(SpeechRecognitionResult result) {
    if (!mounted) return;
    
    // Abaikan result yang datang telat setelah user menekan tombol Berhenti
    if (!_isListening) return;

    setState(() {
      // Selalu simpan di partialText selama sesi berjalan.
      // Kita gabungkan ke _finalText HANYA saat sesi benar-benar selesai
      // (onStatus 'done' atau saat user menekan Berhenti).
      // Ini mencegah duplikasi teks (misal: "Halo halo").
      _partialText = result.recognizedWords;
    });
  }

  void _stopListening() {
    _speech.stop();
    _pulseController.stop();
    _pulseController.reset();
    _timer?.cancel();
    setState(() {
      _isListening = false;
      if (_partialText.isNotEmpty) {
        _finalText += _finalText.isEmpty ? _partialText : ' $_partialText';
      }
      _partialText = '';
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  String get _formattedTime {
    final m = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$m : $s';
  }

  /// Teks lebih dari 5000 karakter tidak dipotong: hasilnya pesan
  /// [SaveStatus.tooLong] yang menyebut panjang teks.
  Future<void> _onSimpan() async {
    if (_isSaving || _finalText.isEmpty) return;
    setState(() => _isSaving = true);
    final result = await RiwayatService().saveEvent(
      kind: RiwayatKind.captionKu,
      text: _finalText,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    showRiwayatSaveResult(context, result);
  }

  // ═══════════════════════════════════════════
  // BUILD
  // ═══════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(child: _buildMainPanel()),
              const SizedBox(height: 16),
              _buildBottomButtons(),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return TemanAppBar.feature(
      FeatureStyle.captionKu,
      onBack: () {
        if (_isListening) _stopListening();
        Navigator.pop(context);
      },
    );
  }

  // ── PANEL UTAMA ──
  Widget _buildMainPanel() {
    final String displayText = _buildDisplayText();
    if (displayText.isNotEmpty) return _buildCaptionView(displayText);
    return _isListening ? _buildTimerView() : _buildIdleView();
  }

  String _buildDisplayText() {
    String text = _finalText;
    if (_partialText.isNotEmpty) {
      text += text.isEmpty ? _partialText : ' $_partialText';
    }
    return text;
  }

  // ── STATE IDLE (belum mulai) ──
  Widget _buildIdleView() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            SpeechBubble(
              padding: EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Text(
                'Ketuk Mulai, lalu ajak bicara. Kata-katanya kutulis di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 19,
                  height: 1.35,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TemanMaskot(size: 190, onTap: () {}),
          ],
        ),
      ),
    );
  }

  // ── STATE LISTENING + TIMER ──
  Widget _buildTimerView() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              width: 250,
              height: 250,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) => CustomPaint(
                  painter: _PulseRingPainter(
                    progress: _pulseController.value,
                    color: FeatureStyle.captionKu.color,
                  ),
                  child: child,
                ),
                child: Center(
                  child: Container(
                    width: 136,
                    height: 136,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.surface,
                      border: Border.all(color: context.colors.textPrimary, width: 4),
                    ),
                    child: Image.asset(
                      FeatureStyle.captionKu.picture,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _formattedTime,
              style: TextStyle(
                color: context.colors.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Aku mendengarkan…',
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── STATE CAPTION TEKS ──
  Widget _buildCaptionView(String displayText) {
    return SizedBox(
      width: double.infinity,
      child: SpeechBubble(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SingleChildScrollView(
                reverse: true,
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    displayText,
                    style: TextStyle(
                      color: context.colors.textPrimary,
                      fontSize: 24,
                      height: 1.45,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            if (_isListening) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildPulsingDot(),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Mendengarkan… $_formattedTime',
                      style: TextStyle(
                        color: context.colors.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── TOMBOL BAWAH ──
  Widget _buildBottomButtons() {
    if (_isListening) {
      return _buildFullButton(
        label: 'Berhenti',
        icon: Icons.stop_rounded,
        color: AppColors.danger,
        onPressed: _stopListening,
      );
    }

    // Ada hasil caption
    if (_finalText.isNotEmpty) {
      return Column(
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _finalText = '';
                      _partialText = '';
                      _elapsedSeconds = 0;
                    });
                  },
                  child: const _FitText('Ulangi'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const _FitText('Ke Beranda'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFullButton(
            label: _isSaving ? 'Menyimpan…' : 'Simpan ke Riwayat',
            color: AppColors.accent,
            textColor: AppColors.ink,
            onPressed: _isSaving ? null : _onSimpan,
          ),
        ],
      );
    }

    return _buildFullButton(
      label: 'Mulai',
      icon: Icons.mic_rounded,
      color: AppColors.primary,
      onPressed: _startListening,
    );
  }

  Widget _buildFullButton({
    required String label,
    required Color color,
    required VoidCallback? onPressed,
    IconData? icon,
    Color textColor = Colors.white,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          minimumSize: const Size(0, 60),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 28),
                const SizedBox(width: 8),
              ],
              Text(label, style: const TextStyle(fontSize: 18)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPulsingDot() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.danger
                .withValues(alpha: 0.5 + 0.5 * _pulseController.value),
          ),
        );
      },
    );
  }
}

class _FitText extends StatelessWidget {
  final String text;

  const _FitText(this.text);

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

// ═══════════════════════════════════════════
// CUSTOM PAINTER: cincin suara yang melebar
// ═══════════════════════════════════════════

class _PulseRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _PulseRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // 3 cincin konsentris yang menyebar
    for (int i = 0; i < 3; i++) {
      final ringProgress = ((progress + i * 0.33) % 1.0);
      final radius = 65.0 + (maxRadius - 65) * ringProgress;
      final opacity = (1.0 - ringProgress) * 0.7;

      final paint = Paint()
        ..color = color.withValues(alpha: opacity.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_PulseRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
