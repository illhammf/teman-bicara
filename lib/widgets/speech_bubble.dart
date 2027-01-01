import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Kotak berbentuk balon bicara, ciri khas Teman Bicara. Dipakai untuk isi yang
/// memang "diucapkan": kata-kata maskot dan kalimat pengguna.
class SpeechBubble extends StatelessWidget {
  final Widget child;

  /// Bawaannya warna kartu yang mengikuti tema.
  final Color? color;
  final BubbleTail tail;
  final EdgeInsetsGeometry padding;

  const SpeechBubble({
    super.key,
    required this.child,
    this.color,
    this.tail = BubbleTail.bottomLeft,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color ?? context.colors.surface,
        shape: BubbleBorder(
          tail: tail,
          // Balon berwarna cerah memakai garis gelap di kedua tema.
          color: color == null ? context.colors.textPrimary : AppColors.ink,
        ),
      ),
      // Ekornya digambar di luar isi.
      child: Padding(
        padding: switch (tail) {
          BubbleTail.left => const EdgeInsets.only(left: BubbleBorder.tailSize),
          _ => const EdgeInsets.only(bottom: BubbleBorder.tailSize),
        },
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Arah ekor balon, menunjuk ke yang sedang bicara.
enum BubbleTail { left, bottomLeft, bottomRight }

class BubbleBorder extends ShapeBorder {
  static const double tailSize = 16;

  final BubbleTail tail;
  final double radius;
  final double width;
  final Color color;

  const BubbleBorder({
    required this.tail,
    required this.color,
    this.radius = 24,
    this.width = 3,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final box = switch (tail) {
      BubbleTail.left => EdgeInsets.only(left: tailSize).deflateRect(rect),
      _ => EdgeInsets.only(bottom: tailSize).deflateRect(rect),
    }.deflate(width / 2);
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(box, Radius.circular(radius)));

    final pointer = Path();
    switch (tail) {
      case BubbleTail.left:
        final y = box.center.dy;
        pointer
          ..moveTo(box.left + 4, y - 12)
          ..quadraticBezierTo(box.left - 4, y + 4, box.left - tailSize + 2, y + 12)
          ..quadraticBezierTo(box.left - 2, y + 14, box.left + 4, y + 10);
      case BubbleTail.bottomLeft:
        final x = box.left + radius + 6;
        pointer
          ..moveTo(x, box.bottom - 4)
          ..quadraticBezierTo(x + 2, box.bottom + 8, x - 10, box.bottom + tailSize - 2)
          ..quadraticBezierTo(x + 16, box.bottom + tailSize - 4, x + 28, box.bottom - 4);
      case BubbleTail.bottomRight:
        final x = box.right - radius - 6;
        pointer
          ..moveTo(x, box.bottom - 4)
          ..quadraticBezierTo(x - 2, box.bottom + 8, x + 10, box.bottom + tailSize - 2)
          ..quadraticBezierTo(x - 16, box.bottom + tailSize - 4, x - 28, box.bottom - 4);
    }
    pointer.close();
    return Path.combine(PathOperation.union, body, pointer);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      getOuterPath(rect),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      BubbleBorder(tail: tail, color: color, radius: radius * t, width: width * t);
}
