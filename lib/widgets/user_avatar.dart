import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/feature_style.dart';

/// Foto profil pengguna; tanpa gambar, sebuah ikon.
class UserAvatar extends StatelessWidget {
  final String asset;
  final double size;

  const UserAvatar({super.key, required this.asset, required this.size});

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      Icons.face_rounded,
      size: size * 0.66,
      color: AppColors.textPrimary,
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textPrimary, width: size * 0.05),
      ),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FeatureStyle.jadwalKu.color,
      ),
      child: asset.isEmpty
          ? fallback
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}
