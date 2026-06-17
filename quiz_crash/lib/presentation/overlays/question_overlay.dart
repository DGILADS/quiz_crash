import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/entities/question.dart' show Question;
import 'package:quiz_crash/presentation/widgets/answer_button.dart'
    show AnswerButton;

/// Overlay que exibe a pergunta atual e quatro botões de resposta.
///
/// Visível durante [PlayingState]. Renderizado sobre o FlameGame em uma Stack.
/// A [Question] vem de [QuizCrashGame.currentQuestion] e é recebida como prop.
/// O callback [onAnswer] mapeia o índice da alternativa pressionada para
/// [GameEvent.answerSelected], que é processado pelo [PlayingState] via
/// [GameEventBus] (fila FIFO drenada a cada frame).
///
/// Layout:
///   - Um card semitransparente posicionado na metade inferior da tela.
///   - Texto da pergunta no topo do card (fonte Inter, 16 px).
///   - Quatro [AnswerButton]s em coluna vertical (largura total), sem
///     clipping — cada botão ocupa a altura necessária para exibir todo
///     o texto da alternativa, inclusive respostas longas.
///
/// Animação: fade-in + slide-up (350 ms) na primeira renderização.
class QuestionOverlay extends StatefulWidget {
  /// Pergunta atual com texto e lista de alternativas.
  final Question question;

  /// Callback chamado quando o jogador toca em uma alternativa.
  /// O índice (`index`) identifica qual [AnswerButton] foi pressionado.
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
    // Controlador de animação configurado via MotionConstants.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.questionAppearMs),
    );
    // Fade-in: opacidade de 0.0 → 1.0 com curva appearCurve (easeOut).
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: MotionConstants.appearCurve),
    );
    // Slide-up: deslocamento vertical de 15% da altura → posição original.
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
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
      child: SlideTransition(
        position: _slideAnimation,
        child: Align(
          // Posiciona o card no terço inferior da tela (~87.5% da altura)
          // para liberar espaço para os meteoros e HUD na parte superior.
          // Movido 20% para baixo em relação ao posicionamento original.
          alignment: const Alignment(0, 0.90),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: BoxDecoration(
              // Fundo dark gray 75% opacidade para contraste com o jogo.
              color: AppColors.withAlpha(AppColors.surfaceDeep, 0.75),
              borderRadius: BorderRadius.circular(16),
            ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Texto da pergunta — centralizado, fonte Inter 16 px.
                  // Reduzido de 18 para 16 para dar mais espaço vertical às
                  // respostas no layout de coluna única.
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      widget.question.text,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  // Botões de resposta em coluna (largura total).
                  // Cada botão ocupa 100% da largura disponível e a altura
                  // é determinada pelo conteúdo — sem clipping, sem corte
                  // de texto, mesmo em respostas longas como explicações
                  // científicas ou definições detalhadas.
                  AnswerButton(
                    label: widget.question.answers[0],
                    index: 0,
                    onTap: () => widget.onAnswer(0),
                  ),
                  const SizedBox(height: 8),
                  AnswerButton(
                    label: widget.question.answers[1],
                    index: 1,
                    onTap: () => widget.onAnswer(1),
                  ),
                  const SizedBox(height: 8),
                  AnswerButton(
                    label: widget.question.answers[2],
                    index: 2,
                    onTap: () => widget.onAnswer(2),
                  ),
                  const SizedBox(height: 8),
                  AnswerButton(
                    label: widget.question.answers[3],
                    index: 3,
                    onTap: () => widget.onAnswer(3),
                  ),
                ],
              ),
          ),
        ),
      ),
    );
  }
}
