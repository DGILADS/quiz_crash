import 'package:flutter/material.dart';

/// A count-down timer bar that visually shows remaining time.
///
/// The bar fills from 100% down to 0% as time elapses. Colour transitions:
///   - **Blue** when more than 10 s remain.
///   - **Yellow** between 5 and 10 s.
///   - **Red pulsing** during the last 5 s (isWarning).
class TimerBar extends StatefulWidget {
  final double remainingSeconds;
  final double totalSeconds;

  const TimerBar({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  @override
  State<TimerBar> createState() => _TimerBarState();
}

class _TimerBarState extends State<TimerBar>
    with SingleTickerProviderStateMixin {
  AnimationController? _pulseController;

  @override
  void initState() {
    super.initState();
    _maybeStartPulse();
  }

  @override
  void didUpdateWidget(TimerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeStartPulse();
  }

  /// Starts the pulse animation when in warning range, stops otherwise.
  void _maybeStartPulse() {
    final isWarning = widget.remainingSeconds > 0 &&
        widget.remainingSeconds <= 5;
    if (isWarning && _pulseController == null) {
      _pulseController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
      );
      _pulseController!.repeat(reverse: true);
      setState(() {});
    } else if (!isWarning && _pulseController != null) {
      _pulseController!.dispose();
      _pulseController = null;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _pulseController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ratio = (widget.totalSeconds > 0)
        ? (widget.remainingSeconds / widget.totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    final Color barColor;
    if (widget.remainingSeconds > 10) {
      barColor = Colors.blue;
    } else if (widget.remainingSeconds > 5) {
      barColor = Colors.amber;
    } else {
      barColor = Colors.red;
    }

    // Pulsing overlay — only active during warning (< 5 s).
    final pulseOpacity = _pulseController?.value ?? 0.0;

    return SizedBox(
      width: 760,
      height: 20,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Stack(
          children: [
            // Background track
            Container(
              width: 760,
              height: 20,
              color: const Color(0xFF2A2A2A),
            ),
            // Filled portion
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 760 * ratio,
              height: 20,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(4),
                  bottomLeft: const Radius.circular(4),
                  topRight: ratio >= 0.99
                      ? const Radius.circular(4)
                      : Radius.zero,
                  bottomRight: ratio >= 0.99
                      ? const Radius.circular(4)
                      : Radius.zero,
                ),
              ),
            ),
            // Pulse glow overlay
            if (pulseOpacity > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: pulseOpacity * 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
