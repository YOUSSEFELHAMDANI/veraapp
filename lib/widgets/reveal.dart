import 'package:flutter/material.dart';

/// A gentle fade + rise entrance used to stage the home screen sections.
///
/// Presentation-only: it does not read data, change layout or intercept taps.
class Reveal extends StatefulWidget {
  final Widget child;

  /// Stagger index (0-based). Each step waits a few milliseconds.
  final int order;

  /// Vertical travel in logical pixels.
  final double offset;

  final Duration duration;

  const Reveal({
    super.key,
    required this.child,
    this.order = 0,
    this.offset = 16,
    this.duration = const Duration(milliseconds: 520),
  });

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(0, widget.offset / 200),
    end: Offset.zero,
  ).animate(_curve);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(Duration(milliseconds: 60 * widget.order), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
