import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Scroll-triggered entrance (the Flutter answer to GSAP ScrollTrigger).
/// Plays once, the first time the widget is ~15% visible.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.dy = 0.08,
  });
  final Widget child;
  final Duration delay;
  final double dy;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  final _key = UniqueKey();
  bool _shown = false;

  void _onVis(VisibilityInfo i) {
    if (_shown || i.visibleFraction < 0.15) return;
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: _onVis,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : Offset(0, widget.dy),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: _shown ? 1 : 0,
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Number that counts up when it scrolls into view.
class CountUp extends StatefulWidget {
  const CountUp({super.key, required this.value, this.decimals = 0, this.suffix = '', this.style});
  final double value;
  final int decimals;
  final String suffix;
  final TextStyle? style;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> {
  final _key = UniqueKey();
  bool _go = false;

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (i) {
        if (!_go && i.visibleFraction > 0.3) setState(() => _go = true);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: _go ? widget.value : 0),
        duration: const Duration(milliseconds: 1800),
        curve: Curves.easeOutExpo,
        builder: (_, v, __) =>
            Text('${v.toStringAsFixed(widget.decimals)}${widget.suffix}', style: widget.style),
      ),
    );
  }
}
