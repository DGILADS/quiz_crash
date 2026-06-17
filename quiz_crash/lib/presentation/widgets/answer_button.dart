import 'package:flutter/material.dart';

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
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Text(
          // Prefixo A), B), C) ou D) conforme o índice (0-3).
          '${_prefixes[index]}) $label',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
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
