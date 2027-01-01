import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../constants/app_colors.dart';
import '../../../../constants/app_theme.dart';
import '../../../../constants/feature_style.dart';
import '../../../../services/sound_fx.dart';
import '../../../../widgets/confetti_burst.dart';
import '../../../../widgets/pop_in.dart';
import '../../../../widgets/speech_bubble.dart';
import '../../../../widgets/teman_app_bar.dart';
import '../../../../widgets/teman_maskot.dart';
import '../../../../widgets/teman_message.dart';
import '../../../../widgets/teman_progress_bar.dart';
import '../../../../widgets/teman_loading.dart';
import '../../domain/entities/ingatku_entity.dart';
import '../providers/ingatku_provider.dart';
import '../widgets/question_card.dart';
import '../widgets/option_button.dart';
import 'result_screen.dart';

class IngatkuKuisScreen extends StatefulWidget {
  const IngatkuKuisScreen({super.key});

  @override
  State<IngatkuKuisScreen> createState() => _IngatkuKuisScreenState();
}

class _IngatkuKuisScreenState extends State<IngatkuKuisScreen> {
  List<IngatkuEntity> _currentQuestions = [];
  int _currentIndex = 0;
  int _score = 0;
  bool _isLoading = true;

  /// Berisi jawaban benar yang baru dipilih, selama maskot bersorak.
  String? _celebrated;
  Timer? _celebration;

  final int _totalQuestions = 10; // Jumlah soal tiap sesi main

  @override
  void initState() {
    super.initState();
    _loadAndPrepareQuestions();
  }

  @override
  void dispose() {
    _celebration?.cancel();
    super.dispose();
  }

  void _loadAndPrepareQuestions() {
    final provider = Provider.of<IngatkuProvider>(context, listen: false);
    
    // Copy list to avoid modifying the original provider data
    List<IngatkuEntity> questions = List.from(provider.semuaData);
    
    if (questions.isNotEmpty) {
      questions.shuffle();
      setState(() {
        // Ambil sejumlah _totalQuestions atau sebanyak data yang ada jika kurang dari 10
        final takeCount = questions.length < _totalQuestions ? questions.length : _totalQuestions;
        _currentQuestions = questions.take(takeCount).toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _checkAnswer(String selectedOption) {
    // Ketukan kedua saat maskot masih bersorak tidak dihitung lagi.
    if (_celebrated != null) return;
    final currentQ = _currentQuestions[_currentIndex];

    if (selectedOption == currentQ.jawabanBenar) {
      SoundFx.play(Sfx.benar);
      setState(() {
        _score++;
        _celebrated = selectedOption;
      });
      _celebration = Timer(const Duration(milliseconds: 1300), _goToNextQuestion);
    } else {
      SoundFx.play(Sfx.salah);
      _showMotivationDialog(currentQ.jawabanBenar);
    }
  }

  void _goToNextQuestion() {
    final takeCount = _currentQuestions.length;
    if (_currentIndex < takeCount - 1) {
      setState(() {
        _currentIndex++;
        _celebrated = null;
      });
    } else {
      _navigateToResult();
    }
  }

  Future<void> _showMotivationDialog(String answer) async {
    const motivations = ['Hampir benar!', 'Tidak apa-apa!', 'Ayo coba lagi nanti!'];

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Center(child: TemanMaskot(size: 130)),
        content: Column(
          children: [
            Text(
              motivations[Random().nextInt(motivations.length)],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Jawabannya: $answer',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Lanjut', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
    if (mounted) _goToNextQuestion();
  }

  void _navigateToResult() {
    SoundFx.play(Sfx.hore);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        // Layar kuis ini sudah tertutup saat hasil tampil, jadi "Main lagi"
        // membuka kuis baru lewat context milik layar hasil.
        builder: (resultContext) => ResultScreen(
          score: _score,
          totalQuestions: _currentQuestions.length,
          onPlayAgain: () => Navigator.pushReplacement(
            resultContext,
            MaterialPageRoute(builder: (_) => const IngatkuKuisScreen()),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _currentQuestions.isEmpty) {
      return Scaffold(
        appBar: const TemanAppBar(title: 'Latihan'),
        body: _isLoading
            ? const TemanLoading(label: 'Menyiapkan soal…')
            : TemanMessage(
                mood: MaskotMood.tidur,
                title: 'Soalnya belum ada',
                body: 'Sambungkan internet, lalu perbarui data di IngatKu.',
                actionLabel: 'Kembali',
                onAction: () => Navigator.pop(context),
              ),
      );
    }

    final question = _currentQuestions[_currentIndex];
    // Urutan jawaban diacak, tetapi tetap selama soal ini tampil.
    final options = List<String>.from(question.pilihanKuis)
      ..shuffle(Random(question.id + _currentIndex));

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: AnnotatedRegion(
        value: purpleSystemBars,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                Expanded(
                  flex: 5,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      PopIn(
                        key: ValueKey(_currentIndex),
                        child: QuestionCard(question: question),
                      ),
                      if (_celebrated != null) ...const [
                        Positioned.fill(child: _Cheer()),
                        Positioned.fill(child: ConfettiBurst()),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Expanded(flex: 4, child: _buildOptions(options)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final total = _currentQuestions.length;
    return Row(
      spacing: 14,
      children: [
        const TemanBackButton(),
        Expanded(
          child: TemanProgressBar(
            value: (_currentIndex + 1) / total,
            color: AppColors.accent,
            background: const Color(0x40FFFFFF),
          ),
        ),
        Text(
          '${_currentIndex + 1} dari $total',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildOptions(List<String> options) {
    final colors = [
      FeatureStyle.captionKu.color,
      FeatureStyle.ekspresiKu.color,
      FeatureStyle.ingatKu.color,
      FeatureStyle.jadwalKu.color,
    ];
    Widget option(int i) => Expanded(
          child: PopIn(
            key: ValueKey('${_currentIndex}_$i'),
            order: i + 2,
            child: OptionButton(
              text: options[i],
              color: colors[i % colors.length],
              correct: _celebrated == options[i],
              onTap: () => _checkAnswer(options[i]),
            ),
          ),
        );
    return Column(
      spacing: 14,
      children: [
        for (var i = 0; i < options.length; i += 2)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                option(i),
                if (i + 1 < options.length) option(i + 1),
              ],
            ),
          ),
      ],
    );
  }
}

/// Maskot bersorak di atas gambar soal.
class _Cheer extends StatelessWidget {
  const _Cheer();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              PopIn(
                child: Semantics(
                  liveRegion: true,
                  child: const SpeechBubble(
                    color: AppColors.accent,
                    padding: EdgeInsets.symmetric(horizontal: 26, vertical: 10),
                    child: Text(
                      'Benar!',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const TemanMaskot(size: 150),
            ],
          ),
        ),
      ),
    );
  }
}
