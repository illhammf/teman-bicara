import 'package:flutter/material.dart';

/// Memunculkan [child] sekali dengan gerakan membal. Beri [order] berurutan
/// supaya beberapa kotak muncul bergantian.
class PopIn extends StatefulWidget {
  final Widget child;
  final int order;

  const PopIn({super.key, required this.child, this.order = 0});

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  static const _step = 60, _pop = 380;

  late final int _delay = _step * widget.order;
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _delay + _pop),
  );
  late final _start = _delay / (_delay + _pop);
  late final _scale = Tween<double>(begin: 0.7, end: 1).animate(
    CurvedAnimation(
      parent: _controller,
      curve: Interval(_start, 1, curve: Curves.easeOutBack),
    ),
  );
  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: Interval(_start, _start + (1 - _start) * 0.5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isCompleted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
