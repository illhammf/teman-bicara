import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../constants/card_role_colors.dart';
import '../models/simbol_model.dart';
import '../utils/card_icons.dart';

/// Gambar kartu. Ikon tampil bila gambarnya tidak ada, belum selesai dimuat,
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
    final icon = Icon(
      cardIcon(card),
      size: size,
      color: CardRoleColors.of(context).label,
    );
    final url = imageUrl;
    if (url == null) return icon;
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      placeholder: (_, __) => icon,
      errorWidget: (_, __, ___) => icon,
    );
  }
}
