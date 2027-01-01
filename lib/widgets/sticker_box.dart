import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Kartu Teman Bicara: tepi lembut dengan alas tebal, bukan bayangan buram.
BoxDecoration stickerBox({
  Color color = AppColors.surface,
  double radius = 24,
  Color edge = AppColors.line,
}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: edge, width: 2),
      boxShadow: [BoxShadow(color: edge, offset: const Offset(0, 4))],
    );

/// Alas lebih gelap untuk kartu berwarna.
Color edgeOf(Color color) =>
    Color.alphaBlend(const Color(0x332A2238), color);

/// Gambar fitur atau ikon di dalam kotak berwarna.
class PictureTile extends StatelessWidget {
  final Color color;
  final double size;
  final String? asset;
  final IconData? icon;

  const PictureTile({
    super.key,
    required this.color,
    this.size = 48,
    this.asset,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(asset == null ? 0 : size * 0.1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: asset == null
          ? Icon(icon, size: size * 0.52, color: AppColors.textPrimary)
          : Image.asset(asset!, excludeFromSemantics: true),
    );
  }
}
