import 'package:quiz_crash/domain/entities/quiz_result.dart';

/// Estado do jogador durante uma partida.
///
/// Entidade imutável — cada acerto ou erro produz uma nova instância via
/// [addCorrect] ou [addWrong]. Mantém o controle de score, streak (sequência
/// de acertos consecutivos), fase atual e histórico de respostas.
///
/// Regras de domínio:
/// - Score nunca é negativo (penalidade zera mas não inverte o sinal).
/// - Streak zera ao errar ([addWrong] seta streak = 0).
/// - NetCorrect = corretas − 0.5 × erradas. Controla progressão entre fases.
/// - Fase atual ([phase]) é determinada pelo netCorrect vs minNetCorrect de cada fase.
class Player {
  /// Pontuação acumulada do jogador. Sempre >= 0.
  final int score;
  /// Sequência de acertos consecutivos. Zera ao errar.
  /// Usado no cálculo do streakBonus: min(streak, maxStreak) × streakBonus.
  final int streak;
  /// Fase atual do jogo (0-based: 0 = fase 1, 4 = fase 5).
  final int phase;
  /// Total de questões respondidas corretamente.
  final int correctAnswers;
  /// Total de questões respondidas incorretamente.
  final int wrongAnswers;
  /// Acertos líquidos = corretas − 0.5 × erradas.
  /// Controla a transição entre fases (comparado com PhaseConfig.minNetCorrect).
  final double netCorrect;
  /// Histórico de resultados por questão (usado para tela de revisão e analytics).
  final List<QuizResult> history;

  const Player({
    this.score = 0,
    this.streak = 0,
    this.phase = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.netCorrect = 0.0,
    this.history = const [],
  });

  /// Retorna um novo Player após acertar uma questão.
  ///
  /// Incrementa streak, correctAnswers e netCorrect (+1.0).
  /// O score não é atualizado aqui — o ScoreService calcula o score
  /// separadamente usando a fórmula completa com bônus e multiplicador.
  Player addCorrect(QuizResult result) {
    return Player(
      score: score,
      streak: streak + 1,
      phase: phase,
      correctAnswers: correctAnswers + 1,
      wrongAnswers: wrongAnswers,
      netCorrect: netCorrect + 1.0,
      history: [...history, result],
    );
  }

  /// Retorna um novo Player após errar uma questão.
  ///
  /// Zera o streak, incrementa wrongAnswers e reduz netCorrect (−0.5).
  /// Penalidade de tempo (−3s) é aplicada pelo TimerService, não aqui.
  Player addWrong(QuizResult result) {
    return Player(
      score: score,
      streak: 0, // Streak sempre zera em erro — regra de domínio.
      phase: phase,
      correctAnswers: correctAnswers,
      wrongAnswers: wrongAnswers + 1,
      netCorrect: netCorrect - 0.5, // Penalidade fixa de −0.5 no netCorrect.
      history: [...history, result],
    );
  }

  /// Cria uma cópia do Player com campos opcionalmente sobrescritos.
  /// Útil para atualizar score e fase após cálculo pelo ScoreService/DifficultyService.
  Player copyWith({
    int? score,
    int? streak,
    int? phase,
    int? correctAnswers,
    int? wrongAnswers,
    double? netCorrect,
    List<QuizResult>? history,
  }) {
    return Player(
      score: score ?? this.score,
      streak: streak ?? this.streak,
      phase: phase ?? this.phase,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      netCorrect: netCorrect ?? this.netCorrect,
      history: history ?? this.history,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Player &&
          score == other.score &&
          streak == other.streak &&
          phase == other.phase &&
          correctAnswers == other.correctAnswers &&
          wrongAnswers == other.wrongAnswers &&
          netCorrect == other.netCorrect;

  @override
  int get hashCode =>
      Object.hash(score, streak, phase, correctAnswers, wrongAnswers, netCorrect);
}
