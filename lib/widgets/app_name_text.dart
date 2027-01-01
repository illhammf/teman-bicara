import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';

/// Nama aplikasi sebagai teks.
///
/// Mengecil bila ruangnya sempit, tidak pernah terpotong.
class AppNameText extends StatelessWidget {
  final double fontSize;
  
  /// Bawaannya ungu yang mengikuti tema.
  final Color? color;

  const AppNameText({
    super.key,
    this.fontSize = 36,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        AppConstants.appName,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: color ?? context.colors.brand,
        ),
      ),
    );
  }
}
