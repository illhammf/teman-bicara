import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'bouncy.dart';

/// Navigasi bawah Beranda. Kotak ungu bergeser ke tab yang dipilih.
class TemanNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const TemanNavBar({super.key, required this.index, required this.onTap});

  static const _items = [
    (Icons.home_rounded, 'Beranda'),
    (Icons.history_rounded, 'Riwayat'),
    (Icons.help_rounded, 'BantuanKu'),
    (Icons.person_rounded, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.line, width: 2)),
      ),
      child: SafeArea(
        top: false,
        // Tingginya tetap, jadi huruf sistem yang sangat besar dibatasi.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: SizedBox(
              height: 62,
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: duration,
                    curve: Curves.easeOutBack,
                    alignment: Alignment(-1 + 2 * index / (_items.length - 1), 0),
                    child: FractionallySizedBox(
                      widthFactor: 1 / _items.length,
                      heightFactor: 1,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final (i, (icon, label)) in _items.indexed)
                        Expanded(child: _item(context, i, icon, label, duration)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    int i,
    IconData icon,
    String label,
    Duration duration,
  ) {
    final selected = i == index;
    final color = selected ? Colors.white : context.colors.textSecondary;
    return Semantics(
      selected: selected,
      child: Bouncy(
        onTap: () => onTap(i),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.15 : 1,
              duration: duration,
              curve: Curves.easeOutBack,
              child: Icon(icon, color: color, size: 25),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
