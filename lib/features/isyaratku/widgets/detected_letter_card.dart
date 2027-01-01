import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/feature_style.dart';
import '../../../widgets/sticker_box.dart';

class DetectedLetterCard extends StatelessWidget {
  final String letter;
  final double confidence;

  const DetectedLetterCard({
    super.key,
    required this.letter,
    this.confidence = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: stickerBox(context, radius: 22),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: FeatureStyle.isyaratKu.color,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              letter.length > 2 ? '?' : letter,
              style: TextStyle(
                color: context.colors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Huruf terdeteksi',
                  style: TextStyle(
                    color: context.colors.brand,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  letter,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: letter.length > 2 ? 12 : 24, // perkecil font jika panjang
                    fontWeight: FontWeight.w800,
                    color: context.colors.textPrimary,
                  ),
                ),
                Text(
                  'Akurasi: ${(confidence * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
