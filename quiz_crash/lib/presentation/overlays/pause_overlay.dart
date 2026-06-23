import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de pausa semitransparente.
///
/// Visível apenas durante [PausedState]. O [QuizCrashGame.isPaused]
/// é `true` enquanto este overlay está ativo. O estado é ativado por
/// [GameEvent.pause] (botão de pause ou app em background) e desativado
/// por [GameEvent.resume]. Os botões emitem eventos diretamente no
/// [QuizCrashGame.eventBus] (GameEventBus), que drena a fila FIFO a
/// cada frame.
///
/// Layout:
///   - Fundo dark gray com 70% de opacidade.
///   - Texto "PAUSADO" centralizado (fonte Orbitron, 40 px).
///   - Botão "Continuar" → emite [GameEvent.resume].
///   - Botão "Sair" → emite [GameEvent.quit].
///   - Animação de fade-in na entrada (300 ms).
class PauseOverlay extends StatefulWidget {
  /// Referência ao jogo para acessar o [GameEventBus].
  final QuizCrashGame game;

  const PauseOverlay({super.key, required this.game});

  @override
  State<PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<PauseOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    // Controlador de animação configurado via MotionConstants.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.pauseFadeMs),
    );
    // Fade-in: opacidade de 0.0 → 1.0 com curva appearCurve (easeOut).
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: MotionConstants.appearCurve),
    );
    // Dispara a animação assim que o overlay é montado.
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
      child: Material(
        type: MaterialType.transparency,
        color: Colors.transparent,
        child: Container(
          // Fundo dark gray semitransparente cobre toda a tela do jogo.
          color: AppColors.withAlpha(AppColors.surfaceDeep, 0.7),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Título "PAUSADO" em fonte Orbitron.
                const Text(
                  'PAUSADO',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    color: AppColors.textPrimary,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.huge),
                // Botão "Continuar" — emite GameEvent.resume via eventBus.
                // O estado PausedState faz exit e restaura o PlayingState salvo.
                ElevatedButton(
                  onPressed: () =>
                      widget.game.eventBus.emit(GameEvent.resume),
                  style: AppButtonStyles.primary,
                  child: const Text('Continuar'),
                ),
                const SizedBox(height: AppSpacing.lg + AppSpacing.xs),
                // Botão "Sair" — exibe confirmação antes de emitir GameEvent.quit.
                // Retorna ao MenuState, descartando a partida atual.
                ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surface,
                        title: const Text(
                          'Sair da partida?',
                          style: TextStyle(
                            fontFamily: 'Orbitron',
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: const Text(
                          'Seu progresso atual será perdido.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                            style: AppButtonStyles.outlined,
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              // Aguarda o fim do frame para garantir que o
                              // overlay do diálogo seja completamente removido
                              // antes de emitir o evento de transição de estado,
                              // evitando conflito entre a desativação da rota
                              // do diálogo e a troca de overlays do jogo.
                              SchedulerBinding.instance
                                  .addPostFrameCallback((_) {
                                widget.game.eventBus.emit(GameEvent.quit);
                              });
                            },
                            style: AppButtonStyles.danger,
                            child: const Text('Sair'),
                          ),
                        ],
                      ),
                    );
                  },
                  style: AppButtonStyles.danger,
                  child: const Text('Sair'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
