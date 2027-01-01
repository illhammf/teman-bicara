import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/feature_style.dart';

/// Bilah atas yang sama di semua layar, dengan tombol kembali yang mudah
/// ditekan anak.
class TemanAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  /// Gambar kecil di kiri judul.
  final Widget? picture;
  final bool showBack;

  /// Bawaannya menutup layar.
  final VoidCallback? onBack;
  final List<Widget>? actions;

  const TemanAppBar({
    super.key,
    required this.title,
    this.picture,
    this.showBack = true,
    this.onBack,
    this.actions,
  });

  /// Judul dan gambar mengikuti fitur, sama dengan kotaknya di Beranda.
  TemanAppBar.feature(FeatureStyle feature, {super.key, this.onBack, this.actions})
      : title = feature.title,
        picture = Image.asset(
          feature.picture,
          height: 40,
          excludeFromSemantics: true,
        ),
        showBack = true;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 60,
      leadingWidth: 68,
      automaticallyImplyLeading: false,
      leading: showBack ? Center(child: TemanBackButton(onPressed: onBack)) : null,
      actions: actions,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (picture != null) ...[
            picture!,
            const SizedBox(width: 10),
          ],
          Flexible(
            child: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
          ),
        ],
      ),
    );
  }
}

class TemanBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const TemanBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded, size: 26),
      style: IconButton.styleFrom(
        backgroundColor: context.colors.primarySoft,
        foregroundColor: context.colors.brand,
        fixedSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      onPressed: onPressed ?? () => Navigator.maybePop(context),
      tooltip: 'Kembali',
    );
  }
}
