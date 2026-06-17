import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/domain/entities/quiz_result.dart' show QuizResult;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Tela de fim de jogo com resumo da partida e revisão de erros.
///
/// Exibe o score final, estatísticas (acertos, erros, melhor streak),
/// e uma seção rolável "Revisão" que lista cada pergunta respondida
/// incorretamente — mostrando a resposta do jogador (vermelho), a
/// resposta correta (verde) e a explicação.
///
/// Ações disponíveis:
///   - "Jogar Novamente" → emite [GameEvent.restart] para reiniciar.
///   - "Menu" → emite [GameEvent.quit] para voltar ao menu inicial.
///
/// Corresponde ao estado pós-jogo, quando todas as perguntas foram
/// respondidas ou o jogador perdeu todas as vidas.
class GameOverScreen extends StatelessWidget {
  final QuizCrashGame game;

  const GameOverScreen({super.key, required this.game});

  /// Constrói o layout de game over: título, score, estatísticas,
  /// revisão de erros e botões de ação (recomeçar ou voltar ao menu).
  @override
  Widget build(BuildContext context) {
    // Recupera o jogador ao final da partida (ou Player vazio como fallback).
    final player = game.gameOverPlayer ?? const Player();
    // Calcula melhor streak a partir do histórico completo de respostas.
    final bestStreak = _computeBestStreak(player.history);

    return Container(
      // Fundo vermelho escuro semi-transparente para tom de "fim de jogo".
      color: const Color(0xCC660000),
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Título "GAME OVER" em Orbitron para consistência visual.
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
            // Score final em destaque (dourado, tabularFigures para alinhamento).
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
            // Linha de estatísticas: acertos (verde), erros (vermelho), streak (laranja).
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
            // Cabeçalho da seção de revisão — só aparece se houve erros.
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
            // Lista rolável com cards de revisão para cada resposta errada.
            Expanded(
              child: _buildReviewList(context, player, game),
            ),
            // Botões de ação: "Jogar Novamente" (restart) e "Menu" (quit).
            // Ambos emitem eventos via EventBus; a transição é tratada pelo core.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      // Emite GameEvent.restart → reinicia o jogo com novas perguntas.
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
                      // Emite GameEvent.quit → volta ao menu inicial.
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

  /// Constrói a lista rolável de cards de revisão para respostas erradas.
  ///
  /// Filtra o histórico do jogador para obter apenas resultados incorretos
  /// e cruza cada resultado com a pergunta original para exibir texto,
  /// resposta do jogador, resposta correta e explicação.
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

  /// Busca uma [Question] pelo [id] na lista completa de perguntas.
  ///
  /// Retorna null se o id não for encontrado (fallback para segurança).
  Question? _findQuestion(List<Question> questions, String id) {
    for (final q in questions) {
      if (q.id == id) return q;
    }
    return null;
  }

  /// Calcula o melhor streak (maior sequência de acertos consecutivos)
  /// a partir do histórico completo de respostas.
  ///
  /// Percorre o array uma única vez (O(n)), resetando o contador atual
  /// sempre que encontra uma resposta errada.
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
// Widgets auxiliares (privados, usados apenas nesta tela)
// ---------------------------------------------------------------------------

/// Chip de exibição de estatística usado na linha de stats.
///
/// Mostra um valor numérico grande (fonte Orbitron, colorido) com um
/// rótulo abaixo em tom mais claro. Ex.: "Acertos: 12", "Erros: 3".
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

/// Card que exibe uma entrada de revisão de resposta errada.
///
/// Mostra o texto da pergunta, a resposta que o jogador deu (vermelho),
/// a resposta correta (verde) e a explicação (itálico cinza), se disponível.
/// Renderiza [SizedBox.shrink] se a pergunta associada não for encontrada.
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
