import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/motion_constants.dart';

/// Barra de tempo regressiva que mostra visualmente quanto tempo
/// resta para responder a pergunta atual.
///
/// A barra diminui de 100% a 0% conforme o tempo passa. Transições de cor:
///   - **Azul** quando restam mais de 10 segundos.
///   - **Amarelo** entre 5 e 10 segundos.
///   - **Vermelho pulsante** durante os últimos 5 segundos (warning).
///
/// O preenchimento é animado via [AnimatedContainer] (150ms de duração)
/// para suavizar a transição visual. O pulso é implementado com um
/// [AnimationController] que faz repeat reverso com opacidade variável.
///
/// Usado por [HudOverlay] na barra superior durante o jogo.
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

  /// Inicializa o estado e verifica se deve iniciar o pulso de warning.
  @override
  void initState() {
    super.initState();
    _maybeStartPulse();
  }

  /// Reavalia o estado de pulso sempre que os segundos restantes mudam.
  @override
  void didUpdateWidget(TimerBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeStartPulse();
  }

  /// Inicia a animação de pulso quando o tempo está na faixa de warning
  /// (≤ 5s), ou interrompe quando sai dessa faixa.
  ///
  /// O pulso é um [AnimationController] com repeat reverso que varia
  /// a opacidade de uma camada branca sobre a barra, criando efeito
  /// de "piscar" para alertar o jogador.
  void _maybeStartPulse() {
    final isWarning = widget.remainingSeconds > 0 &&
        widget.remainingSeconds <= 5;
    if (isWarning && _pulseController == null) {
      _pulseController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: MotionConstants.timerPulseMs),
      );
      _pulseController!.repeat(reverse: true);
      setState(() {});
    } else if (!isWarning && _pulseController != null) {
      _pulseController!.dispose();
      _pulseController = null;
      setState(() {});
    }
  }

  /// Libera o controlador de pulso ao remover o widget.
  @override
  void dispose() {
    _pulseController?.dispose();
    super.dispose();
  }

  /// Constrói a barra de tempo: trilho de fundo + porção preenchida +
  /// overlay de pulso (quando em warning).
  ///
  /// A largura da porção preenchida é `760 * ratio`, onde ratio é a
  /// fração de tempo restante. O [AnimatedContainer] suaviza a transição
  /// em 150ms. Bordas arredondadas à direita só aparecem quando a barra
  /// está ≥ 99% cheia (evita cantos quebrados durante o preenchimento).
  @override
  Widget build(BuildContext context) {
    // Calcula a fração de tempo restante (0.0 = vazio, 1.0 = cheio).
    final ratio = (widget.totalSeconds > 0)
        ? (widget.remainingSeconds / widget.totalSeconds).clamp(0.0, 1.0)
        : 0.0;

    // Define a cor da barra conforme o tempo restante.
    final Color barColor;
    if (widget.remainingSeconds > 10) {
      barColor = AppColors.timerSafe; // Confortável: > 10s.
    } else if (widget.remainingSeconds > 5) {
      barColor = AppColors.timerWarning; // Atenção: entre 5s e 10s.
    } else {
      barColor = AppColors.timerDanger; // Urgente: ≤ 5s.
    }

    // Opacidade do overlay de pulso — só > 0 durante warning (≤ 5s).
    final pulseOpacity = _pulseController?.value ?? 0.0;

    // LayoutBuilder captura a largura disponível do pai (responsivo) —
    // a barra preenche o espaço disponível descontando uma margem
    // horizontal via Padding, evitando overflow em telas estreitas.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double trackWidth = constraints.maxWidth;
          return SizedBox(
            width: trackWidth,
            height: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  // Trilho de fundo (cinza escuro, sempre visível).
                  Container(
                    width: trackWidth,
                    height: 20,
                    color: AppColors.timerTrack,
                  ),
                  // Porção preenchida — largura animada proporcional ao tempo restante.
                  AnimatedContainer(
                    duration: const Duration(
                        milliseconds: MotionConstants.timerBarTransitionMs),
                    width: trackWidth * ratio,
                    height: 20,
                    decoration: BoxDecoration(
                      color: barColor,
                      // Bordas arredondadas condicionais: direita só arredonda
                      // quando a barra está ≥ 99% cheia para evitar aparência
                      // quebrada.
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
                  // Overlay de brilho pulsante — só renderizado durante warning.
                  // [IgnorePointer] para não bloquear interações com overlays acima.
                  if (pulseOpacity > 0)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            // Opacidade máx de 30% modulada pelo valor do pulso.
                            color: Colors.white
                                .withValues(alpha: pulseOpacity * 0.3),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  // Borda vermelha de urgência — só visível durante warning.
                  // Reforça visualmente que o tempo está acabando (F3.A).
                  if (pulseOpacity > 0)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.timerDanger
                                  .withValues(alpha: pulseOpacity * 0.6),
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
