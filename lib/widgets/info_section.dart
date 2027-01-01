import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import 'pop_in.dart';
import 'sticker_box.dart';

/// Kartu berjudul untuk layar informasi. [order] menentukan giliran muncul dan
/// warna ikonnya.
class InfoSection extends StatelessWidget {
  final int order;
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget content;

  const InfoSection({
    super.key,
    required this.order,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final color = FeatureStyle.values[order % FeatureStyle.values.length].color;
    return PopIn(
      order: order,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: stickerBox(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PictureTile(color: color, icon: icon, size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: context.colors.textPrimary,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: context.colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            content,
          ],
        ),
      ),
    );
  }
}

/// Satu butir daftar di layar informasi.
class InfoBullet extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;

  const InfoBullet(
    this.text, {
    super.key,
    this.icon = Icons.check_circle_rounded,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: color ?? context.colors.brand),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                color: context.colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
