import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/domain/entities/quiz_result.dart' show QuizResult;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Full-screen game-over overlay with score summary and wrong-answer review.
///
/// Layout:
///   - Dark red semi-transparent background.
///   - "GAME OVER" title.
///   - Final score and stats (correct, wrong, best streak).
///   - Scrollable "Revisão" section listing every wrong question with
///     the player's answer (red), correct answer (green), and explanation.
///   - "Jogar Novamente" → [GameEvent.restart].
///   - "Menu" → [GameEvent.quit].
class GameOverScreen extends StatelessWidget {
  final QuizCrashGame game;

  const GameOverScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final player = game.gameOverPlayer ?? const Player();
    final bestStreak = _computeBestStreak(player.history);

    return Container(
      color: const Color(0xCC660000),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Title
            const Text(
              'GAME OVER',
              style: TextStyle(
                fontFamily: 'Orbitron',
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: 3,
              ),
            ),
            const SizedBox(height: 16),
            // Score
            Text(
              '${player.score}',
              style: const TextStyle(
                fontFamily: 'Orbitron',
                color: Colors.amber,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 12),
            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _StatChip(
                  label: 'Acertos',
                  value: '${player.correctAnswers}',
                  color: Colors.green,
                ),
                const SizedBox(width: 16),
                _StatChip(
                  label: 'Erros',
                  value: '${player.wrongAnswers}',
                  color: Colors.red,
                ),
                const SizedBox(width: 16),
                _StatChip(
                  label: 'Streak',
                  value: '$bestStreak',
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Review section header
            if (player.history.any((r) => !r.isCorrect))
              const Padding(
                padding: EdgeInsets.only(left: 24, bottom: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Revisão',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            // Scrollable wrong-answer review
            Expanded(
              child: _buildReviewList(context, player, game),
            ),
            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          game.eventBus.emit(GameEvent.restart),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF50),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Jogar Novamente'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () =>
                          game.eventBus.emit(GameEvent.quit),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white24,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Menu'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a scrollable list of wrong-answer review cards.
  Widget _buildReviewList(
    BuildContext context,
    Player player,
    QuizCrashGame game,
  ) {
    final questions = game.context?.questions ?? <Question>[];
    final wrongResults =
        player.history.where((r) => !r.isCorrect).toList();

    if (wrongResults.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum erro! Parabéns!',
          style: TextStyle(color: Colors.white60, fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: wrongResults.length,
      itemBuilder: (context, index) {
        final result = wrongResults[index];
        final question = _findQuestion(questions, result.questionId);

        return _ReviewCard(
          result: result,
          question: question,
          index: index + 1,
        );
      },
    );
  }

  /// Looks up a [Question] by [id] from the full question list.
  Question? _findQuestion(List<Question> questions, String id) {
    for (final q in questions) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// Computes the best streak from the full answer history.
  int _computeBestStreak(List<QuizResult> history) {
    int best = 0;
    int current = 0;
    for (final r in history) {
      if (r.isCorrect) {
        current++;
        if (current > best) best = current;
      } else {
        current = 0;
      }
    }
    return best;
  }
}

// ---------------------------------------------------------------------------
// Helper widgets
// ---------------------------------------------------------------------------

/// Small stat display chip used in the stats row.
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Orbitron',
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

/// Card displaying one wrong-answer review entry.
class _ReviewCard extends StatelessWidget {
  final QuizResult result;
  final Question? question;
  final int index;

  const _ReviewCard({
    required this.result,
    required this.question,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final q = question;
    if (q == null) {
      return const SizedBox.shrink();
    }

    final playerAnswer = result.selectedIndex < q.answers.length
        ? q.answers[result.selectedIndex]
        : '?';
    final correctAnswer = q.answers[q.correctIndex];

    return Card(
      color: const Color(0x99000000),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question number and text
            Text(
              '$index. ${q.text}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            // Player's wrong answer
            Text(
              'Sua resposta: $playerAnswer',
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            // Correct answer
            Text(
              'Resposta correta: $correctAnswer',
              style: const TextStyle(
                color: Colors.greenAccent,
                fontSize: 14,
              ),
            ),
            // Explanation
            if (q.explanation.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                q.explanation,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
