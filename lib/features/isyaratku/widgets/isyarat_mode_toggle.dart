import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../widgets/bouncy.dart';

class IsyaratModeToggle extends StatelessWidget {
  final bool isSibi;
  final ValueChanged<bool> onChanged;

  const IsyaratModeToggle({
    super.key,
    required this.isSibi,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.line, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Bouncy(
              onTap: () => onChanged(true),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: isSibi ? AppColors.primary : context.colors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.pan_tool_outlined,
                      size: 18,
                      color: isSibi ? Colors.white : context.colors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'SIBI',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isSibi ? Colors.white : context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Bouncy(
              onTap: () => onChanged(false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: !isSibi ? AppColors.primary : context.colors.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.back_hand_outlined,
                      size: 18,
                      color: !isSibi ? Colors.white : context.colors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'BISINDO',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: !isSibi ? Colors.white : context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
