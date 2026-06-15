import 'package:flutter/material.dart';

/// Brief visual feedback shown after the player answers a question.
///
///   - `isCorrect == true` → green check-mark (✓).
///   - `isCorrect == false` → red cross (✗).
///
/// Animation sequence (800 ms total):
///   1. Scale 0.5 → 1.2 → 1.0 over 300 ms.
///   2. Fade out over the remaining 500 ms.
///   3. Calls [onComplete] when finished.
class FeedbackOverlay extends StatefulWidget {
  final bool isCorrect;
  final VoidCallback onComplete;

  const FeedbackOverlay({
    super.key,
    required this.isCorrect,
    required this.onComplete,
  });

  @override
  State<FeedbackOverlay> createState() => _FeedbackOverlayState();
}

class _FeedbackOverlayState extends State<FeedbackOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Scale: 0.5 → 1.2 → 1.0 during the first 300 ms.
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.5, end: 1.2), weight: 0.6),
      TweenSequenceItem(tween: Tween<double>(begin: 1.2, end: 1.0), weight: 0.4),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.375, curve: Curves.easeOut),
      ),
    );

    // Opacity: full during the first 300 ms, then fade out.
    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.375, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: Center(
        child: Text(
          widget.isCorrect ? '\u{2713}' : '\u{2717}',
          style: TextStyle(
            color: widget.isCorrect ? Colors.green : Colors.red,
            fontSize: 80,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
