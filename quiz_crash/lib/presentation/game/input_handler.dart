import 'package:flame/components.dart' show Component, HasGameReference;

import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';

/// Flame component that handles user taps with debounce protection.
///
/// Each tap action has its own debounce threshold, configured per the
/// game config's [DebounceConfig]. Taps that arrive before the threshold
/// elapses are silently ignored.
class InputHandler extends Component with HasGameReference<QuizCrashGame> {
  int? pendingAnswerIndex;

  int _lastAnswerTap = 0;
  int _lastPauseTap = 0;
  int _lastResumeTap = 0;
  int _lastRestartTap = 0;

  /// Returns `true` if enough time has passed since [lastTap].
  bool _debounce(int lastTap, int thresholdMs) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return now - lastTap >= thresholdMs;
  }

  /// Called when the player taps an answer option.
  void onTapAnswer(int index) {
    final config = game.context?.config.debounce;
    final threshold = config?.answerTapMs ?? 300;

    if (!_debounce(_lastAnswerTap, threshold)) return;

    _lastAnswerTap = DateTime.now().millisecondsSinceEpoch;
    pendingAnswerIndex = index;
    game.eventBus.emit(GameEvent.answerSelected);
  }

  /// Called when the player taps the pause button.
  void onTapPause() {
    final config = game.context?.config.debounce;
    final threshold = config?.pauseButtonMs ?? 500;

    if (!_debounce(_lastPauseTap, threshold)) return;

    _lastPauseTap = DateTime.now().millisecondsSinceEpoch;
    game.eventBus.emit(GameEvent.pause);
  }

  /// Called when the player taps the resume button.
  void onTapResume() {
    final config = game.context?.config.debounce;
    final threshold = config?.pauseButtonMs ?? 500;

    if (!_debounce(_lastResumeTap, threshold)) return;

    _lastResumeTap = DateTime.now().millisecondsSinceEpoch;
    game.eventBus.emit(GameEvent.resume);
  }

  /// Called when the player taps the restart button.
  void onTapRestart() {
    final config = game.context?.config.debounce;
    final threshold = config?.pauseButtonMs ?? 500;

    if (!_debounce(_lastRestartTap, threshold)) return;

    _lastRestartTap = DateTime.now().millisecondsSinceEpoch;
    game.eventBus.emit(GameEvent.restart);
  }
}
