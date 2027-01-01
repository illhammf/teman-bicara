import 'package:flutter/material.dart';

import '../../../../constants/app_colors.dart';
import '../../../../constants/app_theme.dart';
import '../../../../services/riwayat_service.dart';
import '../../../../utils/uuid.dart';
import '../../../../widgets/confetti_burst.dart';
import '../../../../widgets/pop_in.dart';
import '../../../../widgets/riwayat_save_feedback.dart';
import '../../../../widgets/speech_bubble.dart';
import '../../../../widgets/teman_maskot.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;
  final VoidCallback onPlayAgain;

  const ResultScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.onPlayAgain,
  });

  @override
  Widget build(BuildContext context) {
    // Skor skala 0-100, dibulatkan. Jumlah soal 0 tidak boleh membagi nol.
    final int finalScore = totalQuestions > 0
        ? RiwayatService.quizScore(score, totalQuestions)
        : 0;
    final bool isPassed = finalScore >= 70;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: AnnotatedRegion(
        value: purpleSystemBars,
        child: Stack(
          children: [
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      PopIn(
                        child: SpeechBubble(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 14),
                          child: _Score(
                            score: finalScore,
                            praise: isPassed ? 'Luar biasa!' : 'Tetap semangat!',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TemanMaskot(size: 190, onTap: () {}),
                      const SizedBox(height: 12),
                      Text(
                        isPassed
                            ? '$score dari $totalQuestions jawabanmu benar.'
                            : '$score dari $totalQuestions jawabanmu benar. '
                                'Yuk, latihan lagi!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: onPlayAgain,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.ink,
                            minimumSize: const Size(0, 60),
                          ),
                          child: const Text(
                            'Main lagi',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      QuizSaveButton(
                        correctAnswers: score,
                        totalQuestions: totalQuestions,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Kembali ke IngatKu',
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (isPassed) const Positioned.fill(child: ConfettiBurst()),
          ],
        ),
      ),
    );
  }
}

/// Pujian dan skor yang menghitung naik dari nol.
class _Score extends StatelessWidget {
  final int score;
  final String praise;

  const _Score({required this.score, required this.praise});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          praise,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: context.colors.textPrimary,
          ),
        ),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: score),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
          builder: (context, shown, _) => Text(
            '$shown',
            semanticsLabel: 'Skor $score',
            style: TextStyle(
              fontSize: 76,
              height: 1.1,
              fontWeight: FontWeight.w800,
              color: context.colors.brand,
            ),
          ),
        ),
      ],
    );
  }
}

/// Tombol simpan hasil kuis. Satu hasil kuis memakai satu `id`, jadi ketukan
/// ulang setelah gagal tidak membuat baris ganda di `quiz_attempts`.
class QuizSaveButton extends StatefulWidget {
  final int correctAnswers;
  final int totalQuestions;

  const QuizSaveButton({
    super.key,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  @override
  State<QuizSaveButton> createState() => _QuizSaveButtonState();
}

class _QuizSaveButtonState extends State<QuizSaveButton> {
  final String _attemptId = newUuidV4();
  final DateTime _finishedAt = DateTime.now();
  bool _saving = false;
  bool _saved = false;

  Future<void> _save() async {
    if (_saving || _saved) return;
    setState(() => _saving = true);
    final result = await RiwayatService().saveQuizAttempt(
      correctAnswers: widget.correctAnswers,
      totalQuestions: widget.totalQuestions,
      id: _attemptId,
      occurredAt: _finishedAt,
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = result.isSaved;
    });
    showRiwayatSaveResult(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final label = _saved
        ? 'Sudah Tersimpan'
        : (_saving ? 'Menyimpan…' : 'Simpan ke Riwayat');
    return ElevatedButton(
      key: const ValueKey('quiz_save_button'),
      onPressed: (_saving || _saved) ? null : _save,
      style: ElevatedButton.styleFrom(
        backgroundColor: context.colors.surface,
        foregroundColor: context.colors.brand,
        minimumSize: const Size(double.infinity, 60),
      ),
      child: Text(label, style: const TextStyle(fontSize: 20)),
    );
  }
}
