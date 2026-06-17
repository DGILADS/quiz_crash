/// Resultado de uma questão respondida durante a partida.
///
/// Registra qual questão foi respondida, o índice selecionado, se acertou
/// e quanto tempo levou (em ms). Armazenado no histórico do [Player] para
/// a tela de revisão pós-jogo e para calcular o score acumulado.
///
/// Entidade imutável — cada resposta gera uma nova instância.
class QuizResult {
  /// ID da questão respondida (referencia [Question.id]).
  final String questionId;
  /// Índice da alternativa selecionada pelo jogador (0–3).
  final int selectedIndex;
  /// Se a resposta estava correta (selectedIndex == correctIndex).
  final bool isCorrect;
  /// Tempo que o jogador levou para responder, em milissegundos.
  final double timeTakenMs;

  const QuizResult(
    this.questionId,
    this.selectedIndex,
    this.isCorrect,
    this.timeTakenMs,
  );

  Map<String, dynamic> toJson() => {
        'question_id': questionId,
        'selected_index': selectedIndex,
        'is_correct': isCorrect,
        'time_taken_ms': timeTakenMs,
      };
}
