import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// Nama aplikasi sebagai teks. Pengganti sementara `logo_inkusense.png`, yang
/// gambarnya masih bertuliskan nama lama, sampai logo baru tersedia.
///
/// Mengecil bila ruangnya sempit, tidak pernah terpotong.
class AppNameText extends StatelessWidget {
  final double fontSize;
  final Color color;

  const AppNameText({
    super.key,
    this.fontSize = 36,
    this.color = const Color(0xFF2C74E3),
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
          color: color,
        ),
      ),
    );
  }
}
