import 'package:flutter/material.dart';

import '../constants/card_role_colors.dart';
import '../models/simbol_model.dart';
import 'card_picture.dart';
import 'fit_label.dart';

/// Kartu kata atau ungkapan cepat di papan bicara.
class SimbolCard extends StatelessWidget {
  final BoardCard card;
  final String? imageUrl;
  final VoidCallback onTap;
  final double pictureSize;
  final double fontSize;

  const SimbolCard({
    super.key,
    required this.card,
    required this.imageUrl,
    required this.onTap,
    this.pictureSize = 44,
    this.fontSize = 16,
  });

  static const double _padding = 6;
  static const double _gap = 4;

  /// Tinggi kartu dengan label setinggi [labelHeight] (dua baris).
  static double heightFor({
    required double pictureSize,
    required double labelHeight,
  }) =>
      pictureSize + _gap + labelHeight + 2 * _padding;

  @override
  Widget build(BuildContext context) {
    final colors = CardRoleColors.of(context);
    return Semantics(
      button: true,
      label: card.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: colors.background(card.role),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.label.withValues(alpha: 0.18)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Bunyinya dari SoundFx, bukan bunyi klik bawaan HP.
          enableFeedback: false,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CardPicture(card: card, imageUrl: imageUrl, size: pictureSize),
                const SizedBox(height: _gap),
                FitLabel(
                  card.label,
                  fontSize: fontSize,
                  color: colors.label,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
