import 'package:flutter/material.dart';

import '../../../../constants/app_colors.dart';
import '../../../../widgets/fit_label.dart';

class OptionButton extends StatelessWidget {
  final String text;
  final Color color;

  /// Jawaban ini baru saja dipilih dan benar.
  final bool correct;
  final VoidCallback onTap;

  const OptionButton({
    super.key,
    required this.text,
    required this.color,
    required this.onTap,
    this.correct = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: correct ? AppColors.success : color,
        foregroundColor: correct ? Colors.white : AppColors.textPrimary,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      ),
      // Jawaban panjang turun baris dulu, baru mengecil bila masih tidak muat.
      // Katanya tidak pernah patah di tengah.
      child: LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: constraints.maxWidth,
            child: FitLabel(
              text,
              fontSize: 20,
              maxLines: 3,
              fontWeight: FontWeight.w800,
              color: correct ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
