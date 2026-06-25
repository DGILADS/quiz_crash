import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/domain/entities/quiz_result.dart' show QuizResult;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/widgets/meta_summary_panel.dart'
    show MetaSummaryPanel;

/// Tela de fim de jogo com resumo da partida e revisão de erros.
///
/// Exibe o score final, estatísticas (acertos, erros, melhor streak,
/// precisão), tier de desempenho (S/A/B/C/D), fase alcançada e uma
/// seção rolável "Revisão" com cada pergunta respondida incorretamente.
///
/// Ações disponíveis:
///   - "Jogar Novamente" → emite [GameEvent.startPlay] para reiniciar
///     direto em uma nova partida (pulando o menu).
///   - "Menu" → emite [GameEvent.quit] para voltar ao menu inicial.
///
/// Corresponde ao estado pós-jogo, quando todas as perguntas foram
/// respondidas ou o jogador perdeu todas as vidas.
///
/// Polimento:
///   - Entrance animation escalonada (0–1700ms).
///   - Score com count-up de 0 ao valor final.
///   - Tier badge grande, fase alcançada, precisão percentual.
class GameOverScreen extends StatefulWidget {
  final QuizCrashGame game;

  const GameOverScreen({super.key, required this.game});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  // Intervals de fade-in por seção (todos somam 0..1, total 1700ms).
  late final Animation<double> _titleAnim;
  late final Animation<double> _tierAnim;
  late final Animation<double> _scoreAnim;
  late final Animation<double> _statChipsAnim;
  late final Animation<double> _phaseLabelAnim;
  late final Animation<double> _accuracyChipAnim;
  late final Animation<double> _buttonsAnim;
  // Count-up do score: inicia em 300ms (quando o score aparece) e
  // roda por 1000ms (gameOverCountUpMs) com easeOutCubic.
  late final Animation<double> _scoreCountUp;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );

    // Título: 0 → 300ms (17.6% do total).
    _titleAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 300 / 1700, curve: MotionConstants.appearCurve),
    );
    // Tier: 300 → 700ms (17.6%–41.2%).
    _tierAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(300 / 1700, 700 / 1700,
          curve: MotionConstants.appearCurve),
    );
    // Score: 300 → 700ms (mesma janela do tier).
    _scoreAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(300 / 1700, 700 / 1700,
          curve: MotionConstants.appearCurve),
    );
    // Stat chips (Acertos, Erros, Streak): 700 → 1100ms (41.2%–64.7%).
    _statChipsAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(700 / 1700, 1100 / 1700,
          curve: MotionConstants.appearCurve),
    );
    // Phase label: 1100 → 1400ms (64.7%–82.4%).
    _phaseLabelAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(1100 / 1700, 1400 / 1700,
          curve: MotionConstants.appearCurve),
    );
    // Accuracy chip: 1100 → 1400ms (mesma janela do phase label).
    _accuracyChipAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(1100 / 1700, 1400 / 1700,
          curve: MotionConstants.appearCurve),
    );
    // Botões: 1400 → 1700ms (82.4%–100%).
    _buttonsAnim = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(1400 / 1700, 1.0,
          curve: MotionConstants.appearCurve),
    );
    // Count-up do score: começa em 300ms e vai até 300+1000=1300ms.
    _scoreCountUp = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _entrance,
        curve: const Interval(300 / 1700, 1300 / 1700,
            curve: MotionConstants.emphasisCurve),
      ),
    );

    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Recupera o jogador ao final da partida (ou Player vazio como fallback).
    final player = widget.game.gameOverPlayer ?? const Player();
    // Calcula melhor streak a partir do histórico completo de respostas.
    final bestStreak = _computeBestStreak(player.history);
    // Calcula precisão percentual (guarda contra divisão por zero).
    final totalAnswered = player.correctAnswers + player.wrongAnswers;
    final accuracy = totalAnswered > 0
        ? (player.correctAnswers / totalAnswered) * 100
        : 0.0;
    // Tier de desempenho baseado na precisão.
    final tier = _tierFor(accuracy);
    // Fase alcançada + dificuldade (se acessível via GameContext).
    final phaseReached = player.phase + 1;
    final totalPhases = widget.game.context?.config.phases.length ?? 5;
    final difficulty = _difficultyFor(phaseReached, totalPhases);
    // Score final para o count-up.
    final finalScore = player.score.toDouble();

    return Material(
      type: MaterialType.transparency,
      color: Colors.transparent,
      child: Container(
        color: AppColors.danger.withValues(alpha: 0.8),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Máscara escura sobre a seção de estatísticas.
                Container(
                  color: AppColors.surfaceDeep.withValues(alpha: 0.6),
                  width: double.infinity,
                  padding: const EdgeInsets.only(
                    top: AppSpacing.xl,
                    bottom: AppSpacing.xl,
                  ),
                  child: Column(
                    children: [
                      FadeTransition(
                        opacity: _titleAnim,
                        child: const Text(
                          'GAME OVER',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            color: AppColors.textPrimary,
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FadeTransition(
                        opacity: _tierAnim,
                        child: _TierBadge(tier: tier),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FadeTransition(
                        opacity: _scoreAnim,
                        child: AnimatedBuilder(
                          animation: _scoreCountUp,
                          builder: (context, _) {
                            final value =
                                (finalScore * _scoreCountUp.value).round();
                            return Text(
                              '$value',
                              style: const TextStyle(
                                fontFamily: 'Orbitron',
                                color: AppColors.gold,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      FadeTransition(
                        opacity: _statChipsAnim,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _StatChip(
                              label: 'Acertos',
                              value: '${player.correctAnswers}',
                              color: AppColors.correct,
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            _StatChip(
                              label: 'Erros',
                              value: '${player.wrongAnswers}',
                              color: AppColors.wrong,
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            _StatChip(
                              label: 'Streak',
                              value: '$bestStreak',
                              color: AppColors.streakBase,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FadeTransition(
                        opacity: _phaseLabelAnim,
                        child: Text(
                          'Fase $phaseReached / $totalPhases — $difficulty',
                          style: const TextStyle(
                            fontFamily: 'Orbitron',
                            color: AppColors.textMuted,
                            fontSize: 14,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FadeTransition(
                        opacity: _accuracyChipAnim,
                        child: _StatChip(
                          label: 'Precisão',
                          value: '${accuracy.toStringAsFixed(0)}%',
                          color: _accuracyColor(accuracy),
                        ),
                      ),
                    ],
                  ),
                ),
                // Painel de progressão meta: XP, nível, missão e conquistas.
                if (widget.game.lastMetaSummary != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl, vertical: AppSpacing.md),
                    child: MetaSummaryPanel(
                      summary: widget.game.lastMetaSummary!,
                    ),
                  ),
                // Cabeçalho da seção de revisão — só aparece se houve erros.
                if (player.history.any((r) => !r.isCorrect))
                  const Padding(
                    padding: EdgeInsets.only(
                        left: AppSpacing.xl, bottom: AppSpacing.sm),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Revisão',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                // Lista de revisão: shrinkWrap porque está dentro de
                // SingleChildScrollView (não pode ter altura unbounded via Expanded).
                _buildReviewList(context, player, widget.game),
                // Botões: seguem o conteúdo (sem ficar presos ao rodapé),
                // sempre visíveis após rolar.
                FadeTransition(
                  opacity: _buttonsAnim,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.lg,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () =>
                                widget.game.eventBus.emit(GameEvent.startPlay),
                            style: AppButtonStyles.large,
                            child: const Text('Jogar Novamente'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () =>
                                widget.game.eventBus.emit(GameEvent.quit),
                            style: AppButtonStyles.secondary,
                            child: const Text('Menu'),
                          ),
                        ),
                      ],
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

  /// Mapeia precisão (%) para tier de desempenho.
  /// ≥90 → S, ≥70 → A, ≥50 → B, ≥30 → C, senão D.
  String _tierFor(double accuracy) {
    if (accuracy >= 90) return 'S';
    if (accuracy >= 70) return 'A';
    if (accuracy >= 50) return 'B';
    if (accuracy >= 30) return 'C';
    return 'D';
  }

  /// Cor do chip de precisão: verde se ≥70%, âmbar se ≥40%, vermelho caso contrário.
  Color _accuracyColor(double accuracy) {
    if (accuracy >= 70) return AppColors.correct;
    if (accuracy >= 40) return AppColors.timerWarning;
    return AppColors.wrong;
  }

  /// Rótulo legível para a dificuldade da fase alcançada.
  /// Usa a string `difficulty` da config quando disponível; caso
  /// contrário, classifica pelo número da fase.
  String _difficultyFor(int phaseReached, int totalPhases) {
    final phases = widget.game.context?.config.phases;
    if (phases != null && phaseReached >= 1 && phaseReached <= phases.length) {
      final raw = phases[phaseReached - 1].difficulty;
      // Traduz as chaves do JSON para rótulos amigáveis em PT.
      switch (raw) {
        case 'easy':
          return 'Fácil';
        case 'medium':
          return 'Médio';
        case 'hard':
          return 'Difícil';
        default:
          return raw;
      }
    }
    // Fallback: classifica pelo índice da fase.
    final third = (totalPhases / 3).ceil();
    if (phaseReached <= third) return 'Fácil';
    if (phaseReached <= third * 2) return 'Médio';
    return 'Difícil';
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
          style: TextStyle(color: AppColors.textMuted, fontSize: 18),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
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

/// Badge de tier de desempenho: letra grande (S/A/B/C/D) em container
/// com fundo dourado translúcido e borda dourada. Posicionado entre
/// o score e os stat chips como destaque visual.
class _TierBadge extends StatelessWidget {
  final String tier;

  const _TierBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        border: Border.all(color: AppColors.gold, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        tier,
        style: const TextStyle(
          fontFamily: 'Orbitron',
          color: AppColors.gold,
          fontSize: 48,
          fontWeight: FontWeight.bold,
        ),
      ),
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
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question number and text
            Text(
              '$index. ${q.text}',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Player's wrong answer
            Text(
              'Sua resposta: $playerAnswer',
              style: const TextStyle(
                color: AppColors.wrong,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            // Correct answer
            Text(
              'Resposta correta: $correctAnswer',
              style: const TextStyle(
                color: AppColors.correct,
                fontSize: 14,
              ),
            ),
            // Explanation
            if (q.explanation.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                q.explanation,
                style: TextStyle(
                  color: AppColors.textSecondary,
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
