import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay exibido durante o [LoadingState] — cobre a tela com um fundo
/// semi-transparente e mostra um indicador de progresso (texto pulsante
/// "CARREGANDO..." + três pontos animados em sequência).
///
/// Comportamento:
///   - [enter] do [LoadingState] chama `showOverlay(overlayLoading)`;
///   - [exit]  do [LoadingState] chama `hideOverlay(overlayLoading)`.
///
/// O [game] é mantido como parâmetro para alinhamento com os outros
/// overlays (pausa, game over) e para uso futuro (ex: cancelamento de
/// carregamento). Por enquanto, não é referenciado no build.
class LoadingOverlay extends StatefulWidget {
  final QuizCrashGame game;

  const LoadingOverlay({super.key, required this.game});

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Controlador único: dirige tanto a pulsação do texto quanto a
    // sequência de escala dos três pontos. Reverte no fim de cada ciclo
    // para criar o efeito de "respiração" (reverse).
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.loadingPulseMs),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // Backdrop semi-transparente que escurece o jogo por baixo,
      // focando a atenção no indicador de carregamento.
      color: AppColors.surfaceWithOpacity(0.85),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Texto "CARREGANDO..." — pulsa em opacidade para dar vida
            // ao overlay sem chamar atenção excessiva.
            FadeTransition(
              opacity: _controller,
              child: const Text(
                'CARREGANDO...',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: AppColors.textSecondary,
                  fontSize: 18,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Três pontos em sequência — cada um escala em momentos
            // diferentes do ciclo (offsets 0.0, 0.33, 0.66) usando o
            // mesmo controlador.
            _DotsSpinner(controller: _controller),
          ],
        ),
      ),
    );
  }
}

/// Spinner customizado: três pontos que escalam em onda usando um único
/// [AnimationController] e curvas defasadas.
///
/// O [controller] dirige um [Animation<double>] (o progresso 0..1). Cada
/// ponto usa uma [CurvedAnimation] com intervalo distinto (0.0, 0.33, 0.66)
/// para criar o efeito de propagação da onda.
class _DotsSpinner extends StatelessWidget {
  final AnimationController controller;

  const _DotsSpinner({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Dot(controller: controller, offset: 0.0),
            const SizedBox(width: AppSpacing.sm),
            _Dot(controller: controller, offset: 0.33),
            const SizedBox(width: AppSpacing.sm),
            _Dot(controller: controller, offset: 0.66),
          ],
        );
      },
    );
  }
}

/// Ponto individual do spinner. Escala entre 0.7 e 1.2 com base no
/// [controller] defasado por [offset] (0.0, 0.33 ou 0.66).
class _Dot extends StatelessWidget {
  final AnimationController controller;
  final double offset;

  const _Dot({required this.controller, required this.offset});

  @override
  Widget build(BuildContext context) {
    // Curva com fase deslocada — usa uma Tween invertendo o valor
    // (1 - value) e somando o offset (módulo 1) para criar 3 ondas
    // defasadas a partir de um único controlador.
    final t = ((controller.value + offset) % 1.0);
    // Curva de escala: 0.7 → 1.2 → 0.7 no ciclo completo.
    final scale = 0.7 + 0.5 * (0.5 - (t - 0.5).abs());

    return Transform.scale(
      scale: scale,
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
