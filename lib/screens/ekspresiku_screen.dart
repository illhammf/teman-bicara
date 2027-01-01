import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../services/riwayat_service.dart';
import '../widgets/riwayat_save_feedback.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/bouncy.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_maskot.dart';

class EkspresikuScreen extends StatefulWidget {
  const EkspresikuScreen({super.key});

  @override
  State<EkspresikuScreen> createState() => _EkspresikuScreenState();
}

class _EkspresikuScreenState extends State<EkspresikuScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _textController = TextEditingController();
  final FlutterTts flutterTts = FlutterTts();

  bool _isGenerated = false;
  bool _isPlaying = false;
  String _currentText = '';
  bool _isSaving = false;

  // Animasi untuk waveform palsu saat playing
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _initTts();

    // Setup animasi untuk waveform
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  Future<void> _setIndonesianVoice() async {
    try {
      var isIdAvailable = await flutterTts.isLanguageAvailable("id-ID");
      var isIdShortAvailable = await flutterTts.isLanguageAvailable("id");

      if (isIdAvailable) {
        await flutterTts.setLanguage("id-ID");
      } else if (isIdShortAvailable) {
        await flutterTts.setLanguage("id");
      }

      List<dynamic> voices = await flutterTts.getVoices;
      for (var voice in voices) {
        final locale = voice["locale"]?.toString() ?? "";
        final name = voice["name"]?.toString() ?? "";
        if (locale.startsWith("id") ||
            name.toLowerCase().contains("indonesia") ||
            locale.startsWith("id_ID")) {
          await flutterTts.setVoice({"name": name, "locale": locale});
          debugPrint("Voice dipastikan ke: $name ($locale)");
          break;
        }
      }
    } catch (e) {
      debugPrint("Gagal set voice spesifik: $e");
    }
  }

  Future<void> _initTts() async {
    // Delay kecil sangat membantu di Web karena browser butuh waktu me-load daftar suara
    await Future.delayed(const Duration(milliseconds: 500));

    await _setIndonesianVoice();

    // Mengatur kecepatan TTS agar bicara normal (0.5 = normal di Android)
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setPitch(1.0);

    flutterTts.setStartHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = true;
          _animController.repeat(reverse: true);
        });
      }
    });

    flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _animController.stop();
          _animController.reset();
        });
      }
    });

    flutterTts.setCancelHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _animController.stop();
          _animController.reset();
        });
      }
    });

    flutterTts.setPauseHandler(() {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _animController.stop();
        });
      }
    });

    flutterTts.setErrorHandler((msg) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _animController.stop();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Terjadi kesalahan TTS: $msg')),
        );
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _animController.dispose();
    flutterTts.stop();
    super.dispose();
  }

  void _onGenerateSpeech() {
    String text = _textController.text;

    // Preprocessing (trim dan hapus spasi ganda)
    text = text.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teks tidak boleh kosong')),
      );
      return;
    }

    if (text.length > 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teks maksimal 250 karakter')),
      );
      return;
    }

    setState(() {
      _currentText = text;
      _isGenerated = true;
    });

    // Otomatis play saat generate
    _play();
  }

  Future<void> _play() async {
    // Mencegah antrean suara menumpuk dan bug stuck di browser Web
    await flutterTts.stop();
    await Future.delayed(const Duration(milliseconds: 50));

    // Panggil ulang set voice sebelum play, karena di web daftar suara seringkali lambat dimuat
    await _setIndonesianVoice();

    // Update state langsung agar UI terasa lebih responsif
    if (mounted) {
      setState(() {
        _isPlaying = true;
        _animController.repeat(reverse: true);
      });
    }

    var result = await flutterTts.speak(_currentText);

    // Jika gagal memulai pada web, reset state kembali
    if (result == 0 && mounted) {
      setState(() {
        _isPlaying = false;
        _animController.stop();
        _animController.reset();
      });
    }
  }

  Future<void> _stop() async {
    await flutterTts.stop();
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _animController.stop();
        _animController.reset();
      });
    }
  }

  Future<void> _onSimpan() async {
    if (_isSaving || _currentText.isEmpty) return;
    setState(() => _isSaving = true);
    final result = await RiwayatService().saveEvent(
      kind: RiwayatKind.ekspresiKu,
      text: _currentText,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    showRiwayatSaveResult(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: _isGenerated ? _buildPlayerUI() : _buildInputUI(),
              ),
              const SizedBox(height: 16),
              _isGenerated ? _buildActionButtons() : _buildGenerateButton(),
            ],
          ),
        ),
      ),
    );
  }

  void _backToInput() {
    _stop();
    setState(() => _isGenerated = false);
  }

  PreferredSizeWidget _buildAppBar() {
    // Di layar suara, tombol kembali membuka tulisannya lagi.
    return TemanAppBar.feature(
      FeatureStyle.ekspresiKu,
      onBack: _isGenerated ? _backToInput : null,
    );
  }

  // UI INPUT TEKS
  Widget _buildInputUI() {
    return Column(
      children: [
        Expanded(
          child: SpeechBubble(
            tail: BubbleTail.bottomRight,
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
            child: TextField(
              controller: _textController,
              expands: true,
              maxLines: null,
              maxLength: 250,
              textAlignVertical: TextAlignVertical.top,
              style: TextStyle(
                color: context.colors.textPrimary,
                fontSize: 22,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                hintText: 'Tulis di sini, nanti kubacakan…',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ),
        // Saat keyboard terbuka, ruangnya dipakai untuk menulis.
        if (MediaQuery.viewInsetsOf(context).bottom == 0)
          Align(
            alignment: Alignment.centerRight,
            child: TemanMaskot(size: 120, onTap: () {}),
          ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _onGenerateSpeech,
        style: ElevatedButton.styleFrom(minimumSize: const Size(0, 60)),
        icon: const Icon(Icons.volume_up_rounded, size: 26),
        label: const Text(
          'Bacakan',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }

  // UI PLAYER MODE
  Widget _buildPlayerUI() {
    return Column(
      children: [
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: SpeechBubble(
              color: FeatureStyle.ekspresiKu.color,
              tail: BubbleTail.bottomRight,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Text(
                          _currentText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 26,
                            height: 1.3,
                            fontWeight: FontWeight.w800,
                            color: context.colors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 92, child: _buildWaveform()),
                ],
              ),
            ),
          ),
        ),
        Row(
          children: [
            Bouncy(
              sound: null,
              onTap: _isPlaying ? _stop : _play,
              child: Semantics(
                label: _isPlaying ? 'Hentikan suara' : 'Putar suara',
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: stickerBox(context, 
                    color: AppColors.primary,
                    radius: 42,
                    edge: edgeOf(AppColors.primary),
                  ),
                  child: Icon(
                    _isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
              ),
            ),
            const Spacer(),
            TemanMaskot(size: 120, talking: _isPlaying),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _backToInput();
                  _textController.clear();
                },
                child: const _FitText('Tulis lagi'),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  _stop();
                  Navigator.pop(context);
                },
                child: const _FitText('Ke Beranda'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _onSimpan,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.ink,
            ),
            child: _FitText(_isSaving ? 'Menyimpan…' : 'Simpan ke Riwayat'),
          ),
        ),
      ],
    );
  }

  /// Batang suara yang naik turun selama aplikasi berbicara.
  Widget _buildWaveform() {
    const heights = [30.0, 50.0, 40.0, 70.0, 50.0, 90.0, 60.0, 80.0, 40.0, 60.0, 30.0];
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (i, height) in heights.indexed)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 10,
              height: _isPlaying
                  ? height *
                      (0.5 +
                          0.5 * _animController.value * (i.isEven ? 1 : 0.5))
                  : 14,
              decoration: BoxDecoration(
                color: i.isEven ? AppColors.primary : context.colors.textPrimary,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
        ],
      ),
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
