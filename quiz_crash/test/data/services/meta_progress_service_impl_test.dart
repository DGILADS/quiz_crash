import 'package:flutter_test/flutter_test.dart';

import 'package:quiz_crash/data/services/meta_progress_service_impl.dart';
import 'package:quiz_crash/domain/contracts/i_meta_progress_service.dart';
import 'package:quiz_crash/domain/enums/achievement.dart';

/// [MetaStore] em memória para testes (sem Hive).
class _MemStore implements MetaStore {
  final Map<String, Object> _data = {};
  @override
  Object? get(String key) => _data[key];
  @override
  void put(String key, Object value) => _data[key] = value;
}

GameStats _stats({
  int score = 1000,
  int phaseReached = 2,
  int correct = 8,
  int wrong = 2,
  int maxStreak = 3,
}) =>
    GameStats(
      score: score,
      phaseReached: phaseReached,
      correctAnswers: correct,
      wrongAnswers: wrong,
      maxStreak: maxStreak,
    );

void main() {
  late _MemStore store;
  late MetaProgressServiceImpl service;

  setUp(() {
    store = _MemStore();
    service = MetaProgressServiceImpl(store);
  });

  group('levelFor', () {
    test('level 1 below 300 XP, level 2 at 300', () {
      expect(service.levelFor(0).level, 1);
      expect(service.levelFor(299).level, 1);
      expect(service.levelFor(300).level, 2);
    });

    test('progress within level is reported', () {
      final info = service.levelFor(150);
      expect(info.level, 1);
      expect(info.xpIntoLevel, 150);
      expect(info.xpForNext, 300);
      expect(info.progress, closeTo(0.5, 0.001));
    });
  });

  group('recordGameResult', () {
    test('accumulates XP across games', () {
      final s1 = service.recordGameResult(_stats());
      expect(s1.xpGained, greaterThan(0));
      final xpAfterFirst = s1.level.totalXp;

      final s2 = service.recordGameResult(_stats());
      expect(s2.level.totalXp, xpAfterFirst + s2.xpGained);
    });

    test('unlocks first_game achievement once', () {
      final s1 = service.recordGameResult(_stats());
      expect(s1.newAchievements, contains(Achievement.firstGame));

      final s2 = service.recordGameResult(_stats());
      expect(s2.newAchievements, isNot(contains(Achievement.firstGame)));
    });

    test('unlocks streak/score/phase/sharpshooter on qualifying game', () {
      final s = service.recordGameResult(_stats(
        score: 6000,
        phaseReached: 5,
        correct: 12,
        wrong: 0,
        maxStreak: 5,
      ));
      expect(
        s.newAchievements,
        containsAll(<Achievement>[
          Achievement.streak5,
          Achievement.score5000,
          Achievement.reachPhase5,
          Achievement.sharpshooter,
        ]),
      );
    });

    test('daily mission completes once and awards bonus once', () {
      // 20 acertos no total atingem a meta diária.
      final s1 = service.recordGameResult(_stats(correct: 12, wrong: 0));
      expect(s1.missionJustCompleted, isFalse);

      final s2 = service.recordGameResult(_stats(correct: 12, wrong: 0));
      expect(s2.mission.progress, greaterThanOrEqualTo(20));
      expect(s2.missionJustCompleted, isTrue);

      // Já reivindicada: não dispara de novo.
      final s3 = service.recordGameResult(_stats(correct: 12, wrong: 0));
      expect(s3.missionJustCompleted, isFalse);
    });
  });
}
