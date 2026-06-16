import 'package:flutter/material.dart';

/// A reusable answer button for quiz questions.
///
/// Displays the option label prefixed with "A)", "B)", "C)" or "D)"
/// depending on [index]. The background colour changes based on [isCorrect]:
///   - `null` → neutral dark gray
///   - `true` → green
///   - `false` → red
class AnswerButton extends StatelessWidget {
  final String label;
  final int index;
  final VoidCallback onTap;
  final bool? isCorrect;

  static const List<String> _prefixes = ['A', 'B', 'C', 'D'];

  const AnswerButton({
    super.key,
    required this.label,
    required this.index,
    required this.onTap,
    this.isCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    if (isCorrect == true) {
      bgColor = Colors.green.shade700;
    } else if (isCorrect == false) {
      bgColor = Colors.red.shade700;
    } else {
      bgColor = const Color(0xFF3A3A3A);
    }

    return GestureDetector(
      onTap: isCorrect == null ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Text(
          '${_prefixes[index]}) $label',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
          softWrap: true,
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: true,
            applyHeightToLastDescent: true,
          ),
        ),
      ),
    );
  }
}
