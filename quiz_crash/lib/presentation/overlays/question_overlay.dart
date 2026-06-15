import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/presentation/widgets/answer_button.dart'
    show AnswerButton;

/// Overlay that displays the current question and four answer buttons.
///
/// Layout:
///   - A semi-transparent card centred on the screen.
///   - The question text at the top of the card.
///   - Four [AnswerButton]s arranged in a 2×2 grid below.
///
/// Animate: fade-in + slide-up on first build.
class QuestionOverlay extends StatefulWidget {
  final Question question;
  final void Function(int index) onAnswer;

  const QuestionOverlay({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  @override
  State<QuestionOverlay> createState() => _QuestionOverlayState();
}

class _QuestionOverlayState extends State<QuestionOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 48),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Question text
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    widget.question.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                // Answer buttons — 2×2 grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 3.2,
                  physics: const NeverScrollableScrollPhysics(),
                  children: List.generate(
                    widget.question.answers.length,
                    (i) => AnswerButton(
                      label: widget.question.answers[i],
                      index: i,
                      onTap: () => widget.onAnswer(i),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
