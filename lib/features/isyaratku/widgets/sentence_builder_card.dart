import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../widgets/speech_bubble.dart';

class SentenceBuilderCard extends StatelessWidget {
  final String sentence;

  const SentenceBuilderCard({
    super.key,
    required this.sentence,
  });

  @override
  Widget build(BuildContext context) {
    return SpeechBubble(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Kalimatmu',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                sentence,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
