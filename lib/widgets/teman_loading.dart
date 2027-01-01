import 'dart:math';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Tiga titik yang melompat bergantian, untuk tombol dan tempat sempit.
///
/// Diam bila animasi dimatikan di pengaturan HP.
class TemanDots extends StatefulWidget {
  /// Garis tengah satu titik. Lebar semuanya lima kali ini.
  final double size;

  /// Warna ketiga titik. Kosong berarti ungu dan kuning.
  final Color? color;

  const TemanDots({super.key, this.size = 9, this.color});

  @override
  State<TemanDots> createState() => _TemanDotsState();
}

class _TemanDotsState extends State<TemanDots>
    with SingleTickerProviderStateMixin, _Looping {
  @override
  final loopDuration = const Duration(milliseconds: 1000);

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final brand = context.colors.brand;
    final colors = widget.color == null
        ? [brand, AppColors.accent, brand]
        : List.filled(3, widget.color!);
    return Semantics(
      label: 'Memuat',
      child: SizedBox(
        width: size * 5,
        height: size * 2,
        child: AnimatedBuilder(
          animation: loop,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, color) in colors.indexed)
                Transform.translate(
                  offset: Offset(0, -size * hop(loop.value, start: i * 0.16)),
                  child: Container(
                    width: size,
                    height: size,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Layar tunggu: kedua balon maskot melompat bergantian seperti main
/// trampolin, dengan [label] di bawahnya.
class TemanLoading extends StatefulWidget {
  final String label;
  final double size;

  /// Warna titik dan tulisan, untuk latar yang tidak ikut tema.
  final Color? color;

  const TemanLoading({
    super.key,
    this.label = 'Tunggu sebentar…',
    this.size = 130,
    this.color,
  });

  @override
  State<TemanLoading> createState() => _TemanLoadingState();
}

class _TemanLoadingState extends State<TemanLoading>
    with SingleTickerProviderStateMixin, _Looping {
  @override
  final loopDuration = const Duration(milliseconds: 1300);

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ruang di atas untuk balon yang sedang melompat.
            SizedBox(height: size * 0.16),
            ExcludeSemantics(
              child: SizedBox(
                width: size,
                height: size * 364 / 396,
                child: AnimatedBuilder(
                  animation: loop,
                  builder: (context, _) => Stack(
                    fit: StackFit.expand,
                    clipBehavior: Clip.none,
                    children: [
                      _balloon('ungu', const Alignment(-0.3, 0.45), start: 0),
                      _balloon('kuning', const Alignment(0.4, 0.95), start: 0.5),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: size * 0.1),
            TemanDots(size: max(8, size / 13), color: widget.color),
            const SizedBox(height: 12),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: widget.color ?? context.colors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Balon yang gepeng saat mendarat dan memanjang saat di udara. [foot] titik
  /// pijaknya.
  Widget _balloon(String name, Alignment foot, {required double start}) {
    final up = hop(loop.value, start: start);
    final landing = hop(loop.value, start: start + 0.42, length: 0.2);
    return Transform.translate(
      offset: Offset(0, -up * widget.size * 0.16),
      child: Transform.scale(
        scaleX: 1 - 0.04 * up + 0.09 * landing,
        scaleY: 1 + 0.05 * up - 0.11 * landing,
        alignment: foot,
        child: Image.asset(
          'assets/images/maskot/$name.png',
          cacheWidth:
              (widget.size * MediaQuery.devicePixelRatioOf(context)).round(),
        ),
      ),
    );
  }
}

/// Animasi berulang yang berhenti bila animasi dimatikan di pengaturan HP.
mixin _Looping<T extends StatefulWidget>
    on State<T>, SingleTickerProviderStateMixin<T> {
  Duration get loopDuration;

  late final loop = AnimationController(vsync: this, duration: loopDuration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      loop.reset();
    } else if (!loop.isAnimating) {
      loop.repeat();
    }
  }

  @override
  void dispose() {
    loop.dispose();
    super.dispose();
  }

  /// Tinggi lompatan 0–1 saat [t], dimulai di [start] selama [length] putaran.
  double hop(double t, {required double start, double length = 0.45}) {
    if (!loop.isAnimating) return 0;
    final phase = (t - start) % 1.0;
    return phase < length ? sin(phase / length * pi) : 0;
  }
}
