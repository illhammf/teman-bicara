import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants/card_role_colors.dart';
import '../models/simbol_model.dart';
import '../utils/card_icons.dart';
import '../utils/card_images.dart';

/// Gambar kartu: dari server, lalu gambar bawaan aplikasi, lalu ikon. Yang
/// berikutnya tampil bila yang sebelumnya tidak ada, belum selesai dimuat,
/// atau gagal dimuat.
class CardPicture extends StatelessWidget {
  final BoardCard card;
  final String? imageUrl;
  final double size;

  const CardPicture({
    super.key,
    required this.card,
    required this.imageUrl,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final asset = cardImageAsset(card);
    final icon = Icon(
      cardIcon(card),
      size: size,
      color: CardRoleColors.of(context).label,
    );
    final bundled = asset == null
        ? icon
        : Image.asset(
            asset,
            width: size,
            height: size,
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
            excludeFromSemantics: true,
            errorBuilder: (_, __, ___) => icon,
          );
    final url = imageUrl;
    if (url == null) return bundled;
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      placeholder: (_, __) => bundled,
      errorWidget: (_, __, ___) => bundled,
    );
  }
}
