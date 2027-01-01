import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../constants/app_colors.dart';

class IngatkuCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const IngatkuCachedImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    // Jika URL kosong atau masih pakai format assets lama (belum diedit di DB)
    if (imageUrl.isEmpty || imageUrl.startsWith('assets/')) return _missing();

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => _box(const CircularProgressIndicator()),
      errorWidget: (context, url, error) => _missing(),
    );
  }

  Widget _missing() => _box(
        const Icon(
          Icons.image_rounded,
          color: AppColors.outline,
          size: 56,
          semanticLabel: 'Gambar belum bisa dimuat',
        ),
      );

  Widget _box(Widget child) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );
}
