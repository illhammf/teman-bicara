import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/card_role_colors.dart';
import 'fit_label.dart';

/// Tab papan bicara. Tingginya minimal 48 dp.
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = CardRoleColors.of(context);
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: isSelected ? colors.action : context.colors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: isSelected ? colors.action : context.colors.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Center(
                widthFactor: 1,
                child: FitLabel(
                  label,
                  fontSize: 14,
                  maxLines: 1,
                  color: isSelected ? colors.onAction : context.colors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
