import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/contracts/i_timer_service.dart' show ITimerService;
import 'package:quiz_crash/domain/entities/player.dart' show Player;
import 'package:quiz_crash/presentation/widgets/streak_indicator.dart'
    show StreakIndicator;
import 'package:quiz_crash/presentation/widgets/timer_bar.dart' show TimerBar;

/// Overlay da HUD (Heads-Up Display).
///
/// Sempre visível durante [PlayingState]. Mostra o placar atual, streak,
/// tempo restante e fase. Os dados vêm de [Player] e [ITimerService],
/// recebidos como props pelo [QuizCrashGame.currentPlayer] e
/// [QuizCrashGame.context] (Riverpod/Provider).
///
/// Renderizado acima do FlameGame em uma Stack via [GameWidget.overlayBuilderMap]
/// em modo edge-to-edge: a status bar do sistema é transparente (ver
/// [main]) e o canvas escuro do jogo aparece por trás dela, formando
/// com o conteúdo desta HUD uma ÚNICA faixa unificada no topo da tela.
///
/// Layout (top → bottom):
///   - **Linha 1 (HUD principal):** [StreakIndicator] + indicador de
///     fase "FASE N" + placar tabular + botão de pausa. Englobado por
///     [FittedBox] para auto-encolhimento em telas estreitas.
///   - **Linha 2 (timer):** [TimerBar] centralizada, com largura fluida.
///
/// O conteúdo é totalmente transparente — nenhum [Container] ou [Scaffold]
/// é introduzido; o canvas do Flame (espaço sideral + Terra) é o
/// "background" visual desta overlay. O [SafeArea] superior isola o
/// conteúdo da área ocupada pela status bar do SO (variável por
/// dispositivo, tipicamente 24–44px).
class HudOverlay extends StatefulWidget {
  /// Estado atual do jogador — placar, streak e demais atributos.
  final Player player;

  /// Serviço de timer que fornece tempo restante e limite da fase.
  final ITimerService timerService;

  /// Erros cometidos na fase atual (0-5). Usado para exibir a barra
  /// de progresso de erros que reseta a cada nova fase.
  final int phaseErrors;

  /// Callback disparado quando o jogador toca no botão de pausar.
  /// Quando `null`, o botão fica inativo.
  final VoidCallback? onPause;

  const HudOverlay({
    super.key,
    required this.player,
    required this.timerService,
    this.phaseErrors = 0,
    this.onPause,
  });

  @override
  State<HudOverlay> createState() => _HudOverlayState();
}

class _HudOverlayState extends State<HudOverlay>
    with SingleTickerProviderStateMixin {
  /// Score currently shown in the HUD. Driven by [_scoreAnimation].
  int _displayedScore = 0;

  /// Drives the score count-up animation.
  late final AnimationController _scoreController;

  /// Animated tween from previous score to current score.
  late Animation<double> _scoreAnimation;

  /// Previous [CurvedAnimation] que precisa ser disposed antes de criar
  /// um novo em [didUpdateWidget], evitando acúmulo de listeners no
  /// [_scoreController] ao longo de múltiplas atualizações de score.
  CurvedAnimation? _previousCurve;

  @override
  void initState() {
    super.initState();
    // Seed displayed score with the player's current score so the first
    // frame (and the very first `pumpWidget` in tests) renders the correct
    // value. The count-up animation is intentionally NOT triggered on the
    // first build — it fires on every score change in `didUpdateWidget`.
    _displayedScore = widget.player.score;
    _scoreController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.scoreCountUpMs),
    );
    _scoreController.addListener(_onScoreTick);
  }

  @override
  void didUpdateWidget(covariant HudOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldScore = oldWidget.player.score;
    final newScore = widget.player.score;
    if (oldScore != newScore) {
      // Descarta o CurvedAnimation anterior para evitar acúmulo de
      // listeners no _scoreController.
      _previousCurve?.dispose();
      // Replace the tween and run the controller from 0 with the new range.
      // The tween carries the visible start value; resetting the controller
      // is what re-triggers the animation.
      final curve = CurvedAnimation(
        parent: _scoreController,
        curve: MotionConstants.emphasisCurve,
      );
      _previousCurve = curve;
      _scoreAnimation = curve.drive(
        Tween<double>(begin: oldScore.toDouble(), end: newScore.toDouble()),
      );
      _scoreController.forward(from: 0.0);
    }
  }

  void _onScoreTick() {
    setState(() {
      _displayedScore = _scoreAnimation.value.floor();
    });
  }

  @override
  void dispose() {
    _scoreController.removeListener(_onScoreTick);
    _scoreController.dispose();
    super.dispose();
  }

  /// Returns a color for the phase label that escalates with intensity.
  ///
  /// Phase 0–1: muted white. Phase 2–3: amber. Phase 4+: red.
  Color _phaseColor(int phase) {
    if (phase >= 4) return AppColors.timerDanger;
    if (phase >= 2) return AppColors.timerWarning;
    return AppColors.textMuted;
  }

  /// Padding lateral responsivo: tablets (≥ 600px) ganham respiro extra
  /// para que o conteúdo não pareça esticado; telefones usam o ritmo
  /// padrão do design system.
  double _sidePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 600) return AppSpacing.xl;
    return AppSpacing.lg;
  }

  /// Constrói a HUD unificada.
  ///
  /// Estrutura:
  ///   1. [SafeArea] superior — isola o conteúdo da status bar do SO.
  ///   2. [Padding] lateral responsivo (lg em telefone, xl em tablet).
  ///   3. [Column] com crossAxisAlignment.stretch para que a linha HUD
  ///      ocupe toda a largura e o [FittedBox] possa escalá-la.
  ///   4. Linha 1: [FittedBox] envolvendo [StreakIndicator], "FASE N",
  ///      placar tabular e botão de pausa. [FittedBox] garante que o
  ///      conjunto se ajusta em telas ≤ 360px sem overflow.
  ///   5. Barra de erros azul — progressão 0-5 erros na fase.
  ///   6. Linha 2: [TimerBar] centralizada, com seu próprio [LayoutBuilder].
  ///
  /// Nenhum background é aplicado — o canvas do Flame atravessa a overlay.
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: true,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _sidePadding(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Respiro mínimo entre o final da status bar e a linha HUD.
            const SizedBox(height: AppSpacing.xs),
            // Linha HUD principal: streak | fase | placar | pausa.
            // FittedBox escala o conjunto para baixo em telas estreitas
            // (≤ 360px) sem disparar overflow; em tablets o conteúdo
            // permanece no tamanho natural, centralizado.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Streak + multiplicador (invisível se streak < 1).
                  StreakIndicator(
                    streak: widget.player.streak,
                    multiplier: _computeMultiplier(widget.player.streak),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  // Indicador de fase — cor escala por intensidade.
                  Text(
                    'FASE ${widget.player.phase + 1}',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      color: _phaseColor(widget.player.phase),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  // Placar com figuras tabulares para evitar oscilação
                  // de largura durante a animação de count-up.
                  Text(
                    '$_displayedScore',
                    style: const TextStyle(
                      fontFamily: 'Orbitron',
                      color: AppColors.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Botão de pausa — debounce de 500ms aplicado no inputHandler.
                  IconButton(
                    icon: const Icon(
                      Icons.pause,
                      color: AppColors.textSecondary,
                      size: 28,
                    ),
                    onPressed: widget.onPause,
                    tooltip: 'Pausar',
                    splashRadius: 24,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Barra de erros azul — progressão 0-5 erros na fase.
            // Fica invisível quando não há erros; preenche proporcionalmente
            // até o vermelho nos últimos 2 erros (alerta visual).
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 4,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      color: AppColors.timerTrack,
                    ),
                    FractionallySizedBox(
                      widthFactor: widget.phaseErrors / 5,
                      child: Container(
                        color: widget.phaseErrors >= 4
                            ? AppColors.timerDanger
                            : AppColors.timerSafe,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Barra de tempo regressiva — centralizada, com seu próprio
            // LayoutBuilder interno para preencher a largura disponível.
            Center(
              child: TimerBar(
                remainingSeconds: widget.timerService.remaining,
                totalSeconds: widget.timerService.limit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Calcula o multiplicador aproximado de pontuação a partir do streak.
  ///
  /// Usa a mesma fórmula de [ScoreServiceImpl.calculateMultiplier].
  /// Valores sincronizados com game_config.json: maxStreak = 5, maxMultiplier = 3.0.
  double _computeMultiplier(int streak) {
    const maxStreak = 5;
    const maxMultiplier = 3.0;
    final effective = streak < maxStreak ? streak : maxStreak;
    return 1.0 + (effective / maxStreak) * (maxMultiplier - 1.0);
  }
}
