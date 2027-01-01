import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../constants/app_colors.dart';
import '../../../../widgets/teman_loading.dart';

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
    if (imageUrl.isEmpty || imageUrl.startsWith('assets/')) {
      return _missing(context);
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => _box(context, const TemanDots()),
      errorWidget: (context, url, error) => _missing(context),
    );
  }

  Widget _missing(BuildContext context) => _box(
        context,
        Icon(
          Icons.image_rounded,
          color: context.colors.outline,
          size: 56,
          semanticLabel: 'Gambar belum bisa dimuat',
        ),
      );

  Widget _box(BuildContext context, Widget child) => Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.colors.primarySoft,
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );
}
