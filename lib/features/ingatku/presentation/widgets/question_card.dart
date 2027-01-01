import 'package:flutter/material.dart';

import '../../../../constants/app_colors.dart';
import '../../../../widgets/sticker_box.dart';
import '../../domain/entities/ingatku_entity.dart';
import 'ingatku_cached_image.dart';

class QuestionCard extends StatelessWidget {
  final IngatkuEntity question;

  const QuestionCard({super.key, required this.question});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: stickerBox(context, radius: 30),
      child: Column(
        children: [
          // Pertanyaan panjang mengecil, supaya gambarnya tetap besar.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.13,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 300),
                child: Text(
                  question.pertanyaan,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.3,
                    fontWeight: FontWeight.w800,
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: IngatkuCachedImage(
                imageUrl: question.gambarUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
