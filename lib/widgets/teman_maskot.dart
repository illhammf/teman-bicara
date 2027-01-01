import 'dart:math';

import 'package:flutter/material.dart';

import '../services/sound_fx.dart';

/// Maskot Teman Bicara: dua balon yang mengobrol bergantian.
///
/// Saat muncul, kedua balon membal masuk lalu mengobrol sebentar. Bila [onTap]
/// diisi, ketukan membuat mereka mengobrol lagi dengan suara balon. Selama [talking] bernilai
/// true, obrolannya tidak berhenti.
class TemanMaskot extends StatefulWidget {
  final double size;
  final bool talking;
  final VoidCallback? onTap;

  const TemanMaskot({
    super.key,
    required this.size,
    this.talking = false,
    this.onTap,
  });

  @override
  State<TemanMaskot> createState() => _TemanMaskotState();
}

class _TemanMaskotState extends State<TemanMaskot>
    with TickerProviderStateMixin {
  late final _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Satu putaran obrolan: balon ungu, lalu balon kuning.
  late final _chat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final _motion = Listenable.merge([_entrance, _chat]);
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _entrance.value = 1;
      _chat.reset();
    } else if (_entrance.isDismissed) {
      _entrance.forward().whenComplete(_startChat);
    }
  }

  @override
  void didUpdateWidget(TemanMaskot old) {
    super.didUpdateWidget(old);
    if (old.talking != widget.talking) _startChat();
  }

  void _startChat() {
    if (!mounted || _still) return;
    if (widget.talking) {
      _chat.repeat();
    } else {
      _chat.forward(from: 0);
    }
  }

  void _onTap() {
    _startChat();
    SoundFx.play(Sfx.obrol);
    widget.onTap!();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _chat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mascot = ExcludeSemantics(
      child: SizedBox(
        width: widget.size,
        height: widget.size * 364 / 396,
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => Stack(
            fit: StackFit.expand,
            children: [
              _bubble('ungu', const Alignment(-0.3, -0.2), from: 0, turn: 0),
              _bubble('kuning', const Alignment(0.4, 0.3), from: 0.35, turn: 0.5),
            ],
          ),
        ),
      ),
    );
    if (widget.onTap == null) return mascot;
    return GestureDetector(onTap: _onTap, child: mascot);
  }

  /// [from] saat balon mulai muncul; [turn] saat gilirannya bicara.
  Widget _bubble(
    String name,
    Alignment center, {
    required double from,
    required double turn,
  }) {
    final shown = Interval(from, from + 0.6, curve: Curves.easeOutBack)
        .transform(_entrance.value);
    final speaking = ((_chat.value - turn) / 0.45).clamp(0.0, 1.0);
    final wave = sin(speaking * pi);
    final cacheWidth =
        (widget.size * MediaQuery.devicePixelRatioOf(context)).round();
    Widget picture(String file) => Image.asset(
          'assets/images/maskot/$file.png',
          cacheWidth: cacheWidth,
        );

    return Transform.rotate(
      angle: sin(speaking * 4 * pi) * 0.05,
      alignment: center,
      child: Transform.scale(
        scale: max(0, shown) * (1 + 0.07 * wave),
        alignment: center,
        child: Stack(
          fit: StackFit.expand,
          children: [
            picture(name),
            // Ditumpuk, bukan ditukar, supaya tidak berkedip saat dimuat.
            Opacity(
              opacity: wave > 0.25 ? 1 : 0,
              child: picture('${name}_bicara'),
            ),
          ],
        ),
      ),
    );
  }
}
