import 'dart:math';

import 'package:flutter/material.dart';

/// Ukuran huruf terbesar, paling besar [desired], supaya [label] muat di
/// [maxWidth] dalam [maxLines] baris tanpa memotong kata.
double fitLabelFontSize({
  required String label,
  required double maxWidth,
  required double desired,
  required TextStyle style,
  int maxLines = 2,
  double min = 10,
}) {
  TextPainter layout(String text, double size) => TextPainter(
        text: TextSpan(text: text, style: style.copyWith(fontSize: size)),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: maxLines,
      );

  // Kata terpanjang harus muat dalam satu baris.
  var widest = 0.0;
  for (final word in label.split(' ')) {
    final painter = layout(word, desired)..layout();
    widest = max(widest, painter.width);
    painter.dispose();
  }
  var size = widest <= maxWidth
      ? desired
      : (desired * maxWidth / widest * 2).floorToDouble() / 2;

  while (size > min) {
    final painter = layout(label, size)..layout(maxWidth: maxWidth);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    if (fits) break;
    size -= 0.5;
  }
  return max(size, min);
}

/// Label yang mengikuti ukuran huruf sistem dan mengecil hanya bila tidak
/// muat, sehingga tidak pernah terpotong.
class FitLabel extends StatelessWidget {
  final String label;

  /// Sebelum dikalikan ukuran huruf sistem.
  final double fontSize;
  final Color color;
  final FontWeight fontWeight;
  final int maxLines;

  const FitLabel(
    this.label, {
    super.key,
    required this.fontSize,
    required this.color,
    this.fontWeight = FontWeight.w700,
    this.maxLines = 2,
  });

  /// Tinggi baris, sebagai kelipatan ukuran huruf.
  static const double _lineHeight = 1.15;

  /// Ruang untuk [lines] baris. Flutter membulatkan tinggi setiap baris.
  static double heightFor(BuildContext context, double fontSize, int lines) =>
      (MediaQuery.textScalerOf(context).scale(fontSize) * _lineHeight)
          .ceilToDouble() *
      lines;

  static TextStyle styleOf(
    BuildContext context, {
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) =>
      DefaultTextStyle.of(context).style.copyWith(
            color: color,
            fontWeight:
                MediaQuery.boldTextOf(context) ? FontWeight.w700 : fontWeight,
            height: _lineHeight,
            letterSpacing: 0,
          );

  @override
  Widget build(BuildContext context) {
    final style = styleOf(context, fontWeight: fontWeight, color: color);
    final desired = MediaQuery.textScalerOf(context).scale(fontSize);
    return LayoutBuilder(
      builder: (context, constraints) => Text(
        label,
        textAlign: TextAlign.center,
        maxLines: maxLines,
        textScaler: TextScaler.noScaling,
        style: style.copyWith(
          fontSize: fitLabelFontSize(
            label: label,
            maxWidth: constraints.maxWidth,
            desired: desired,
            style: style,
            maxLines: maxLines,
          ),
        ),
      ),
    );
  }
}
