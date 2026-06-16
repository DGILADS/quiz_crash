import 'package:flutter/material.dart';

/// Displays the player's current answer streak and score multiplier.
///
/// Visual rules:
///   - `streak == 0` → completely invisible (SizedBox.shrink).
///   - `streak >= 1` → "🔥 x{streak}" in orange.
///   - `multiplier > 1` → additionally shows "{multiplier}x" in gold.
///   - A brief scale-up animation plays each time the streak increments.
class StreakIndicator extends StatefulWidget {
  final int streak;
  final double multiplier;

  const StreakIndicator({
    super.key,
    required this.streak,
    required this.multiplier,
  });

  @override
  State<StreakIndicator> createState() => _StreakIndicatorState();
}

class _StreakIndicatorState extends State<StreakIndicator>
    with SingleTickerProviderStateMixin {
  AnimationController? _scaleController;
  Animation<double>? _scaleAnimation;
  int _lastStreak = 0;

  @override
  void didUpdateWidget(StreakIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.streak > _lastStreak && widget.streak > 0) {
      _playScaleUp();
    }
    _lastStreak = widget.streak;
  }

  void _playScaleUp() {
    _scaleController?.dispose();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController!, curve: Curves.elasticOut),
    );
    _scaleController!.forward();
    setState(() {});
  }

  @override
  void dispose() {
    _scaleController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.streak < 1) {
      return const SizedBox.shrink();
    }

    final scale = _scaleAnimation?.value ?? 1.0;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
          Text(
            '\u{1F525} x${widget.streak}',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: Colors.orange,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
        ),
        if (widget.multiplier > 1) ...[
          const SizedBox(width: 8),
          Text(
            '${widget.multiplier}x',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: Color(0xFFFFD700),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );

    if (_scaleController == null) return content;

    return ListenableBuilder(
      listenable: _scaleController!,
      builder: (context, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: content,
    );
  }
}
