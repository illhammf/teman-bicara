import 'dart:math';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/feature_style.dart';

/// Kertas warna-warni yang meledak sekali saat muncul, lalu hilang. Tidak
/// menghalangi sentuhan, dan tidak tampil bila animasi dimatikan di HP.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key});

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && _controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _Confetti(_controller), size: Size.infinite),
    );
  }
}

class _Confetti extends CustomPainter {
  static final _colors = [
    AppColors.accent,
    for (final feature in FeatureStyle.values) feature.color,
  ];

  final Animation<double> time;

  _Confetti(this.time) : super(repaint: time);

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    if (t == 0 || t == 1) return;
    final random = Random(7);
    final origin = Offset(size.width / 2, size.height * 0.4);
    final reach = min(size.width, 480) * 0.75;
    final paint = Paint();
    for (var i = 0; i < 42; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final speed = reach * (0.35 + 0.65 * random.nextDouble());
      final spin = (random.nextDouble() - 0.5) * 14;
      final out = Curves.easeOutCubic.transform(t) * speed;
      final position = origin +
          Offset(cos(angle) * out, sin(angle) * out + 260 * t * t);
      paint.color = _colors[i % _colors.length]
          .withValues(alpha: (2.5 * (1 - t)).clamp(0, 1));
      canvas
        ..save()
        ..translate(position.dx, position.dy)
        ..rotate(spin * t);
      if (i.isEven) {
        canvas.drawRRect(
          RRect.fromLTRBR(-7, -4, 7, 4, const Radius.circular(2)),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, 5, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti old) => false;
}
