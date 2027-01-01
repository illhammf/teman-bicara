import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/feature_style.dart';

/// Foto profil pengguna; tanpa gambar, sebuah ikon.
class UserAvatar extends StatelessWidget {
  /// Gambar di aplikasi, atau alamat foto akun Google.
  final String asset;
  final double size;

  const UserAvatar({super.key, required this.asset, required this.size});

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      Icons.face_rounded,
      size: size * 0.66,
      color: AppColors.ink,
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: size * 0.05),
      ),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FeatureStyle.jadwalKu.color,
      ),
      child: asset.isEmpty
          ? fallback
          : Image(
              image: asset.startsWith('http')
                  ? NetworkImage(asset)
                  : AssetImage(asset) as ImageProvider,
              width: size,
              height: size,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}
