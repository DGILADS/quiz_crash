import 'package:hive/hive.dart' show Box;

import 'package:quiz_crash/domain/contracts/i_meta_progress_service.dart';
import 'package:quiz_crash/domain/entities/meta_progress.dart';
import 'package:quiz_crash/domain/enums/achievement.dart';

/// [MetaStore] respaldado por uma box (untyped) do Hive.
class HiveMetaStore implements MetaStore {
  final Box _box;
  HiveMetaStore(this._box);

  @override
  Object? get(String key) => _box.get(key);

  @override
  void put(String key, Object value) {
    // ignore: discarded_futures
    _box.put(key, value);
  }
}

/// Implementação do [IMetaProgressService].
///
/// Persiste XP, contagem de partidas, missão diária e conquistas num
/// [MetaStore]. Tudo é chave-valor simples — não há schema tipado, evitando
/// migrações de adapter do Hive.
class MetaProgressServiceImpl implements IMetaProgressService {
  final MetaStore _store;

  MetaProgressServiceImpl(this._store);

  // Chaves de persistência.
  static const _kXp = 'meta_xp';
  static const _kGames = 'meta_games';
  static const _kDailyDate = 'meta_daily_date';
  static const _kDailyProgress = 'meta_daily_progress';
  static const _kDailyClaimed = 'meta_daily_claimed';
  static const _kAchievements = 'meta_achievements';

  // Parâmetros da missão diária.
  static const _dailyTarget = 20;
  static const _dailyBonusXp = 150;
  static const _dailyDescription = 'Acerte 20 perguntas hoje';

  // ── Curva de nível ─────────────────────────────────────────────────────────

  /// Deriva o nível a partir do XP total. Curva progressiva: o nível 2 exige
  /// 300 XP e cada nível seguinte exige +150 XP que o anterior.
  LevelInfo levelFor(int xp) {
    var level = 1;
    var remaining = xp;
    var need = 300;
    while (remaining >= need) {
      remaining -= need;
      level++;
      need += 150;
    }
    return LevelInfo(
      level: level,
      xpIntoLevel: remaining,
      xpForNext: need,
      totalXp: xp,
    );
  }

  // ── Leitura ────────────────────────────────────────────────────────────────

  int _xp() => (_store.get(_kXp) as int?) ?? 0;
  int _games() => (_store.get(_kGames) as int?) ?? 0;

  List<String> _achievementKeys() =>
      (_store.get(_kAchievements) as List?)?.cast<String>() ?? const [];

  String _today() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  @override
  LevelInfo currentLevel() => levelFor(_xp());

  @override
  Set<Achievement> unlockedAchievements() {
    final result = <Achievement>{};
    for (final key in _achievementKeys()) {
      final a = Achievement.fromKey(key);
      if (a != null) result.add(a);
    }
    return result;
  }

  @override
  DailyMissionState currentMission() {
    final sameDay = (_store.get(_kDailyDate) as String?) == _today();
    final progress = sameDay ? ((_store.get(_kDailyProgress) as int?) ?? 0) : 0;
    final claimed =
        sameDay ? ((_store.get(_kDailyClaimed) as bool?) ?? false) : false;
    return DailyMissionState(
      description: _dailyDescription,
      progress: progress,
      target: _dailyTarget,
      claimed: claimed,
    );
  }

  // ── Registro de partida ──────────────────────────────────────────────────

  @override
  MetaSummary recordGameResult(GameStats stats) {
    final xpBefore = _xp();
    final previousLevel = levelFor(xpBefore).level;

    final totalGames = _games() + 1;
    _store.put(_kGames, totalGames);

    // Missão diária (reseta se mudou o dia).
    final mission = _updateDailyMission(stats.correctAnswers);
    final missionBonus = mission.justCompleted ? _dailyBonusXp : 0;

    // XP da partida + bônus de missão.
    final baseXp = (stats.score ~/ 10) +
        stats.phaseReached * 25 +
        stats.correctAnswers * 5;
    final xpGained = baseXp + missionBonus;
    final xpAfter = xpBefore + xpGained;
    _store.put(_kXp, xpAfter);

    // Conquistas novas.
    final newAchievements = _evaluateAchievements(stats, totalGames);

    return MetaSummary(
      xpGained: xpGained,
      level: levelFor(xpAfter),
      previousLevel: previousLevel,
      mission: mission.state,
      missionJustCompleted: mission.justCompleted,
      newAchievements: newAchievements,
    );
  }

  ({DailyMissionState state, bool justCompleted}) _updateDailyMission(
      int correctAnswers) {
    final today = _today();
    final sameDay = (_store.get(_kDailyDate) as String?) == today;
    final prevProgress =
        sameDay ? ((_store.get(_kDailyProgress) as int?) ?? 0) : 0;
    final prevClaimed =
        sameDay ? ((_store.get(_kDailyClaimed) as bool?) ?? false) : false;

    final progress = prevProgress + correctAnswers;
    final isComplete = progress >= _dailyTarget;
    final justCompleted = isComplete && !prevClaimed;
    final claimed = prevClaimed || isComplete;

    _store.put(_kDailyDate, today);
    _store.put(_kDailyProgress, progress);
    _store.put(_kDailyClaimed, claimed);

    return (
      state: DailyMissionState(
        description: _dailyDescription,
        progress: progress,
        target: _dailyTarget,
        claimed: claimed,
      ),
      justCompleted: justCompleted,
    );
  }

  List<Achievement> _evaluateAchievements(GameStats s, int totalGames) {
    final unlocked = _achievementKeys().toSet();
    final newly = <Achievement>[];

    void check(Achievement a, bool earned) {
      if (earned && !unlocked.contains(a.key)) {
        unlocked.add(a.key);
        newly.add(a);
      }
    }

    check(Achievement.firstGame, totalGames >= 1);
    check(Achievement.streak5, s.maxStreak >= 5);
    check(Achievement.score5000, s.score >= 5000);
    check(Achievement.reachPhase5, s.phaseReached >= 5);
    check(Achievement.sharpshooter,
        s.wrongAnswers == 0 && s.correctAnswers >= 10);

    if (newly.isNotEmpty) {
      _store.put(_kAchievements, unlocked.toList());
    }
    return newly;
  }
}
