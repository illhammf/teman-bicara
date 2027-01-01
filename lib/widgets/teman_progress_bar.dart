import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Bilah kemajuan yang terisi perlahan setiap [value] (0–1) bertambah.
class TemanProgressBar extends StatelessWidget {
  final double value;
  final Color color;
  final Color background;

  const TemanProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.primary,
    this.background = AppColors.primarySoft,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, shown, _) => LinearProgressIndicator(
        value: shown,
        minHeight: 14,
        borderRadius: BorderRadius.circular(7),
        color: color,
        backgroundColor: background,
      ),
    );
  }
}
