// ---------------------------------------------------------------------------
// Sub-configs (plain data classes)
// ---------------------------------------------------------------------------

class ScreenConfig {
  final int width;
  final int height;

  const ScreenConfig({required this.width, required this.height});

  factory ScreenConfig.fromJson(Map<String, dynamic> json) => ScreenConfig(
        width: (json['width'] as num).toInt(),
        height: (json['height'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {'width': width, 'height': height};
}

class PhaseConfig {
  final int number;
  final int timeSeconds;
  final double meteorSpeed;
  final double scoreMultiplier;
  final int minNetCorrect;
  final String difficulty;

  const PhaseConfig({
    required this.number,
    required this.timeSeconds,
    required this.meteorSpeed,
    required this.scoreMultiplier,
    required this.minNetCorrect,
    required this.difficulty,
  });

  factory PhaseConfig.fromJson(Map<String, dynamic> json) => PhaseConfig(
        number: (json['id'] as num).toInt(),
        timeSeconds: (json['time'] as num).toInt(),
        meteorSpeed: (json['meteor_speed'] as num).toDouble(),
        scoreMultiplier: (json['score_multiplier'] as num).toDouble(),
        minNetCorrect: (json['min_net_correct'] as num).toInt(),
        difficulty: json['difficulty'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': number,
        'time': timeSeconds,
        'meteor_speed': meteorSpeed,
        'score_multiplier': scoreMultiplier,
        'min_net_correct': minNetCorrect,
        'difficulty': difficulty,
      };
}

class ScoreConfig {
  final int basePoints;
  final int streakBonus;
  final int maxStreak;
  final double maxMultiplier;
  final double maxTimeBonus;

  const ScoreConfig({
    required this.basePoints,
    required this.streakBonus,
    required this.maxStreak,
    required this.maxMultiplier,
    this.maxTimeBonus = 60.0,
  });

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

class PenaltyConfig {
  final int wrongAnswerTimeLoss;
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

class DebounceConfig {
  final int answerTapMs;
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

// ---------------------------------------------------------------------------
// GameConfig
// ---------------------------------------------------------------------------

class GameConfig {
  final ScreenConfig screen;
  final List<PhaseConfig> phases;
  final ScoreConfig score;
  final PenaltyConfig penalty;
  final DebounceConfig debounce;

  const GameConfig({
    required this.screen,
    required this.phases,
    required this.score,
    required this.penalty,
    required this.debounce,
  });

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
      );

  Map<String, dynamic> toJson() => {
        'screen': screen.toJson(),
        'phases': phases.map((p) => p.toJson()).toList(),
        'score': score.toJson(),
        'penalty': penalty.toJson(),
        'debounce': debounce.toJson(),
      };

  void validate() {
    if (phases.isEmpty) {
      throw AssertionError('GameConfig must have at least one phase');
    }
    if (phases.first.minNetCorrect != 0) {
      throw AssertionError(
        'First phase must have minNetCorrect == 0, got ${phases.first.minNetCorrect}',
      );
    }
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
