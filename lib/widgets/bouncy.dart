import 'package:flutter/material.dart';

import '../services/sound_fx.dart';

/// Membuat [child] mengecil saat disentuh lalu membal kembali, dengan bunyi
/// kecil.
class Bouncy extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  /// Bunyi saat ditekan. Null untuk tombol yang memutar suaranya sendiri.
  final Sfx? sound;

  const Bouncy({
    super.key,
    required this.child,
    required this.onTap,
    this.sound = Sfx.ketuk,
  });

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> {
  bool _down = false;

  void _set(bool down) {
    if (widget.onTap != null && _down != down) setState(() => _down = down);
  }

  void _tap() {
    final sound = widget.sound;
    if (sound != null) SoundFx.play(sound);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap == null ? null : _tap,
        child: AnimatedScale(
          scale: _down ? 0.94 : 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : Duration(milliseconds: _down ? 80 : 280),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: widget.child,
        ),
      ),
    );
  }
}
