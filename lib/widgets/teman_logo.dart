import 'package:flutter/material.dart';

/// Logo Teman Bicara, dua balon bicara yang tersenyum. Hanya hiasan, jadi
/// dilewati pembaca layar.
class TemanLogo extends StatelessWidget {
  final double size;

  const TemanLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_teman_bicara.png',
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      excludeFromSemantics: true,
    );
  }
}
