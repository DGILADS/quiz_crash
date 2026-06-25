// ---------------------------------------------------------------------------
// Sub-configs — classes de dados puros que representam seções do JSON de
// configuração do jogo (game_config.json). Cada uma é imutável e possui
// fromJson/toJson para serialização.
// ---------------------------------------------------------------------------

/// Dimensões da tela do jogo.
///
/// Define a resolução lógica usada para posicionamento dos componentes
/// visuais (meteoros, Terra, explosões). Não é a resolução física do
/// dispositivo — o Flame faz o escalonamento internamente.
class ScreenConfig {
  /// Largura lógica em pixels.
  final int width;
  /// Altura lógica em pixels.
  final int height;

  const ScreenConfig({required this.width, required this.height});

  // Converte JSON para ScreenConfig — valores numéricos são truncados para int.
  factory ScreenConfig.fromJson(Map<String, dynamic> json) => ScreenConfig(
        width: (json['width'] as num).toInt(),
        height: (json['height'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {'width': width, 'height': height};
}

/// Configuração de uma fase do jogo.
///
/// O jogo tem 5 fases (Phase 1–5) com dificuldade crescente: o tempo diminui,
/// a velocidade dos meteoros aumenta e o multiplicador de pontuação sobe.
/// A transição entre fases é controlada por [minNetCorrect]: o jogador precisa
/// acumular essa quantidade de acertos líquidos (corretas − 0.5 × erradas)
/// para avançar para a próxima fase.
class PhaseConfig {
  /// Número da fase (1-based). Ex: 1 = "Fácil", 5 = "Impossível".
  final int number;
  /// Tempo máximo da fase em segundos. Diminui a cada fase.
  final int timeSeconds;
  /// Velocidade de queda do meteoro em px/s. Aumenta a cada fase.
  final double meteorSpeed;
  /// Multiplicador aplicado à pontuação bruta nesta fase. Ex: 1.0 na fase 1, 3.0 na fase 5.
  final double scoreMultiplier;
  /// Acertos líquidos mínimos para desbloquear esta fase (não-decrecente entre fases).
  /// A fase 1 sempre tem minNetCorrect == 0.
  final int minNetCorrect;
  /// Rótulo descritivo da dificuldade (ex: "Fácil", "Médio", "Difícil").
  final String difficulty;
  /// Nome do arquivo de sprite (em assets/images/) exibido como objeto principal desta fase.
  final String sprite;
  /// Número de acertos consecutivos necessários para avançar desta fase para a próxima.
  final int correctsToAdvance;

  const PhaseConfig({
    required this.number,
    required this.timeSeconds,
    required this.meteorSpeed,
    required this.scoreMultiplier,
    required this.minNetCorrect,
    required this.difficulty,
    this.sprite = 'earth.png',
    this.correctsToAdvance = 3,
  });

  // No JSON o campo se chama 'id', mas no domínio usamos 'number' por clareza.
  factory PhaseConfig.fromJson(Map<String, dynamic> json) => PhaseConfig(
        number: (json['id'] as num).toInt(),
        timeSeconds: (json['time'] as num).toInt(),
        meteorSpeed: (json['meteor_speed'] as num).toDouble(),
        scoreMultiplier: (json['score_multiplier'] as num).toDouble(),
        minNetCorrect: (json['min_net_correct'] as num).toInt(),
        difficulty: json['difficulty'] as String,
        sprite: json['sprite'] as String? ?? 'earth.png',
        correctsToAdvance: (json['corrects_to_advance'] as num?)?.toInt() ?? 3,
      );

  Map<String, dynamic> toJson() => {
        'id': number,
        'time': timeSeconds,
        'meteor_speed': meteorSpeed,
        'score_multiplier': scoreMultiplier,
        'min_net_correct': minNetCorrect,
        'difficulty': difficulty,
        'sprite': sprite,
        'corrects_to_advance': correctsToAdvance,
      };
}

/// Configuração das regras de pontuação.
///
/// A fórmula de score por questão é:
///   (basePoints + timeBonus + streakBonus) × multiplier
/// Onde timeBonus é proporcional ao tempo restante (máx [maxTimeBonus]),
/// streakBonus é [streakBonus] × streak (capado em [maxStreak]),
/// e multiplier é o multiplicador da fase atual (capado em [maxMultiplier]).
class ScoreConfig {
  /// Pontos base por acerto, antes de bônus e multiplicador.
  final int basePoints;
  /// Bônus adicional por cada nível de streak. Ex: streak 3 → +3 × streakBonus.
  final int streakBonus;
  /// Streak máximo considerado para bônus. Acima disso o bônus não aumenta.
  final int maxStreak;
  /// Multiplicador máximo aplicável (evita que fases finais distorçam o score).
  final double maxMultiplier;
  /// Teto do bônus de tempo em pontos. Default 60.0 — evita que respostas
  /// instantâneas gerem pontuação desproporcional.
  final double maxTimeBonus;

  const ScoreConfig({
    required this.basePoints,
    required this.streakBonus,
    required this.maxStreak,
    required this.maxMultiplier,
    this.maxTimeBonus = 60.0,
  });

  // maxTimeBonus é opcional no JSON; se ausente, usa o default 60.0.
  factory ScoreConfig.fromJson(Map<String, dynamic> json) => ScoreConfig(
        basePoints: (json['base_points'] as num).toInt(),
        streakBonus: (json['streak_bonus'] as num).toInt(),
        maxStreak: (json['max_streak'] as num).toInt(),
        maxMultiplier: (json['max_multiplier'] as num).toDouble(),
        maxTimeBonus: (json['max_time_bonus'] as num?)?.toDouble() ?? 60.0,
      );

  Map<String, dynamic> toJson() => {
        'base_points': basePoints,
        'streak_bonus': streakBonus,
        'max_streak': maxStreak,
        'max_multiplier': maxMultiplier,
        'max_time_bonus': maxTimeBonus,
      };
}

/// Penalidades aplicadas quando o jogador erra uma questão.
///
/// Cada erro causa duas penalidades simultâneas:
/// 1. Perda de tempo: −[wrongAnswerTimeLoss] segundos do cronômetro da fase.
/// 2. Perda de acerto líquido: −[wrongAnswerNetLoss] no netCorrect (afeta
///    o progresso entre fases, podendo regredir).
class PenaltyConfig {
  /// Segundos removidos do tempo restante ao errar (ex: 3s).
  final int wrongAnswerTimeLoss;
  /// Valor subtraído do netCorrect ao errar (ex: 0.5).
  /// NetCorrect = corretas − wrongAnswerNetLoss × erradas.
  final double wrongAnswerNetLoss;

  const PenaltyConfig({
    required this.wrongAnswerTimeLoss,
    required this.wrongAnswerNetLoss,
  });

  factory PenaltyConfig.fromJson(Map<String, dynamic> json) => PenaltyConfig(
        wrongAnswerTimeLoss: (json['wrong_answer_time_loss'] as num).toInt(),
        wrongAnswerNetLoss: (json['wrong_answer_net_loss'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'wrong_answer_time_loss': wrongAnswerTimeLoss,
        'wrong_answer_net_loss': wrongAnswerNetLoss,
      };
}

/// Configuração de debounce para inputs do jogador.
///
/// Evita que toques acidentais ou múltiplos registrem ações duplicadas.
/// Cada tipo de interação tem seu próprio intervalo mínimo entre eventos.
class DebounceConfig {
  /// Tempo mínimo (ms) entre toques consecutivos em botões de resposta.
  /// Default típico: 300ms.
  final int answerTapMs;
  /// Tempo mínimo (ms) entre acionamentos consecutivos do botão de pause.
  /// Default típico: 500ms — mais longo que o tap de resposta para evitar
  /// pausas acidentais durante jogo rápido.
  final int pauseButtonMs;

  const DebounceConfig({
    required this.answerTapMs,
    required this.pauseButtonMs,
  });

  factory DebounceConfig.fromJson(Map<String, dynamic> json) => DebounceConfig(
        answerTapMs: (json['answer_tap_ms'] as num).toInt(),
        pauseButtonMs: (json['pause_button_ms'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'answer_tap_ms': answerTapMs,
        'pause_button_ms': pauseButtonMs,
      };
}

/// Configuração do sistema de power-ups.
///
/// Controla a chance de conceder um power-up a cada acerto e os parâmetros
/// de cada efeito. Totalmente opcional no JSON — se a seção `powerups`
/// estiver ausente, usa os defaults abaixo.
class PowerUpConfig {
  /// Chance (0.0–1.0) de conceder um power-up aleatório a cada acerto.
  final double spawnChance;
  /// Duração (s) do efeito de câmera-lenta.
  final double slowMoSeconds;
  /// Fator de velocidade aplicado a meteoro e cronômetro durante a câmera-lenta
  /// (ex: 0.5 = metade da velocidade).
  final double slowMoFactor;
  /// Quantidade de acertos com pontuação dobrada após ativar "Pontos 2×".
  final int doublePointsAnswers;

  const PowerUpConfig({
    this.spawnChance = 0.22,
    this.slowMoSeconds = 6.0,
    this.slowMoFactor = 0.5,
    this.doublePointsAnswers = 3,
  });

  factory PowerUpConfig.fromJson(Map<String, dynamic> json) => PowerUpConfig(
        spawnChance: (json['spawn_chance'] as num?)?.toDouble() ?? 0.22,
        slowMoSeconds: (json['slowmo_seconds'] as num?)?.toDouble() ?? 6.0,
        slowMoFactor: (json['slowmo_factor'] as num?)?.toDouble() ?? 0.5,
        doublePointsAnswers:
            (json['double_points_answers'] as num?)?.toInt() ?? 3,
      );

  Map<String, dynamic> toJson() => {
        'spawn_chance': spawnChance,
        'slowmo_seconds': slowMoSeconds,
        'slowmo_factor': slowMoFactor,
        'double_points_answers': doublePointsAnswers,
      };
}

// ---------------------------------------------------------------------------
// GameConfig — configuração raiz do jogo, agrega todas as sub-configs.
// Carregada de game_config.json via rootBundle no boot.
// ---------------------------------------------------------------------------

/// Configuração global do jogo, carregada de game_config.json.
///
/// Agrega todas as sub-configurações: tela, fases, pontuação, penalidades
/// e debounce. O método [validate] garante invariantes de domínio no boot
/// (ex: fases com minNetCorrect não-decrecente).
class GameConfig {
  /// Dimensões lógicas da tela.
  final ScreenConfig screen;
  /// Lista ordenada de fases (índice 0 = fase 1). Deve ser não-vazia.
  final List<PhaseConfig> phases;
  /// Regras de pontuação (base, bônus, tetos).
  final ScoreConfig score;
  /// Penalidades por erro (perda de tempo e netCorrect).
  final PenaltyConfig penalty;
  /// Intervalos de debounce para inputs.
  final DebounceConfig debounce;
  /// Parâmetros do sistema de power-ups (opcional — usa defaults se ausente).
  final PowerUpConfig powerups;

  const GameConfig({
    required this.screen,
    required this.phases,
    required this.score,
    required this.penalty,
    required this.debounce,
    this.powerups = const PowerUpConfig(),
  });

  // Desserialização hierárquica: cada seção do JSON é delegada à sua sub-classe.
  factory GameConfig.fromJson(Map<String, dynamic> json) => GameConfig(
        screen: ScreenConfig.fromJson(json['screen'] as Map<String, dynamic>),
        phases: (json['phases'] as List<dynamic>)
            .map((e) => PhaseConfig.fromJson(e as Map<String, dynamic>))
            .toList(),
        score: ScoreConfig.fromJson(json['score'] as Map<String, dynamic>),
        penalty:
            PenaltyConfig.fromJson(json['penalty'] as Map<String, dynamic>),
        debounce:
            DebounceConfig.fromJson(json['debounce'] as Map<String, dynamic>),
        powerups: json['powerups'] != null
            ? PowerUpConfig.fromJson(json['powerups'] as Map<String, dynamic>)
            : const PowerUpConfig(),
      );

  Map<String, dynamic> toJson() => {
        'screen': screen.toJson(),
        'phases': phases.map((p) => p.toJson()).toList(),
        'score': score.toJson(),
        'penalty': penalty.toJson(),
        'debounce': debounce.toJson(),
        'powerups': powerups.toJson(),
      };

  /// Valida invariantes de domínio. Lança [AssertionError] se violadas.
  ///
  /// Regras verificadas:
  /// 1. Deve haver pelo menos uma fase.
  /// 2. A primeira fase deve ter minNetCorrect == 0 (todos começam nela).
  /// 3. minNetCorrect deve ser não-decrecente entre fases consecutivas
  ///    (jogador não pode "pular" uma fase sem atingir o requisito).
  void validate() {
    if (phases.isEmpty) {
      throw AssertionError('GameConfig must have at least one phase');
    }
    // Fase 1 é a fase inicial — não exige acertos prévios.
    if (phases.first.minNetCorrect != 0) {
      throw AssertionError(
        'First phase must have minNetCorrect == 0, got ${phases.first.minNetCorrect}',
      );
    }
    // Garante progressão monotônica: cada fase exige ≥ acertos que a anterior.
    for (int i = 1; i < phases.length; i++) {
      if (phases[i].minNetCorrect < phases[i - 1].minNetCorrect) {
        throw AssertionError(
          'Phase minNetCorrect values must be non-decreasing. '
          'Phase ${phases[i].number} (${phases[i].minNetCorrect}) < '
          'Phase ${phases[i - 1].number} (${phases[i - 1].minNetCorrect})',
        );
      }
    }
  }
}
