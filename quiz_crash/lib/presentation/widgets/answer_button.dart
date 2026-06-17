import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';

/// Botão de alternativa para uma pergunta do quiz.
///
/// Renderiza o texto da alternativa prefixado com "A)", "B)", "C)" ou "D)"
/// conforme o [index]. A cor de fundo muda dinamicamente com base em [isCorrect]:
///   - `null` → cinza escuro neutro (ainda não respondida / selecionável).
///   - `true` → verde (resposta correta).
///   - `false` → vermelho (resposta errada).
///
/// Quando [isCorrect] não é null, o botão é desabilitado (onTap ignorado),
/// evitando múltiplos toques após a resposta. O debounce de 300ms é aplicado
/// no [QuestionOverlay] que contém este botão, não aqui.
///
/// Usado por [QuestionOverlay] para renderizar as 4 alternativas de cada pergunta.
class AnswerButton extends StatelessWidget {
  final String label;
  final int index;
  final VoidCallback onTap;
  final bool? isCorrect;

  static const List<String> _prefixes = ['A', 'B', 'C', 'D'];

  /// Estilo do texto da alternativa — Inter 16 w500.
  /// Reduzido de 18 para 16 para garantir que respostas longas caibam
  /// no grid 2x2 com o card posicionado na metade inferior.
  static const TextStyle _answerTextStyle = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  const AnswerButton({
    super.key,
    required this.label,
    required this.index,
    required this.onTap,
    this.isCorrect,
  });

  /// Constrói o botão com cor dinâmica e estado de toque condicional.
  ///
  /// A lógica de cor segue: verde para acerto, vermelho para erro,
  /// cinza neutro quando o estado ainda é desconhecido (null).
  /// O [GestureDetector] ignora toques quando [isCorrect] já foi definido.
  @override
  Widget build(BuildContext context) {
    // Define a cor de fundo conforme o estado da resposta.
    final Color bgColor;
    if (isCorrect == true) {
      bgColor = Colors.green.shade700; // Acerto: verde escuro.
    } else if (isCorrect == false) {
      bgColor = Colors.red.shade700; // Erro: vermelho escuro.
    } else {
      bgColor = const Color(0xFF3A3A3A); // Neutro: cinza escuro (não respondida).
    }

    return GestureDetector(
      // Desabilita o toque após a resposta ser revelada (isCorrect != null).
      onTap: isCorrect == null ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.md),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          // Prefixo A), B), C) ou D) conforme o índice (0-3).
          '${_prefixes[index]}) $label',
          style: _answerTextStyle.copyWith(height: 1.2),
          textAlign: TextAlign.center,
          softWrap: true,
          // Garante altura consistente do texto mesmo com fontes que variam.
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: true,
            applyHeightToLastDescent: true,
          ),
        ),
      ),
    );
  }
}
