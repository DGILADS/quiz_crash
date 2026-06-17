import 'package:flame/components.dart' show Component, HasGameReference;

import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';

/// Componente Flame que captura toques do jogador com proteção de debounce.
///
/// Cada ação de toque (responder, pausar, retomar, reiniciar) possui seu
/// próprio limiar de debounce, configurado via [DebounceConfig] (300ms para
/// resposta, 500ms para pause/resume/restart). Toques que chegam antes do
/// limiar expirar são silenciosamente ignorados, evitando cliques duplos
/// acidentais. O handler mapeia cada toque válido para um [GameEvent] e
/// emite no [GameEventBus] do [QuizCrashGame].
class InputHandler extends Component with HasGameReference<QuizCrashGame> {
  /// Índice da resposta pendente de processamento pelo estado atual.
  int? pendingAnswerIndex;

  // Timestamps do último toque válido para cada ação (em ms desde epoch).
  int _lastAnswerTap = 0;
  int _lastPauseTap = 0;
  int _lastResumeTap = 0;
  int _lastRestartTap = 0;

  /// Retorna `true` se já passou tempo suficiente desde [lastTap].
  bool _debounce(int lastTap, int thresholdMs) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return now - lastTap >= thresholdMs;
  }

  /// Chamado quando o jogador toca em uma opção de resposta.
  void onTapAnswer(int index) {
    final config = game.context?.config.debounce;
    final threshold = config?.answerTapMs ?? 300;

    if (!_debounce(_lastAnswerTap, threshold)) return;

    _lastAnswerTap = DateTime.now().millisecondsSinceEpoch;
    pendingAnswerIndex = index;
    game.eventBus.emit(GameEvent.answerSelected);
  }

  /// Chamado quando o jogador toca no botão de pausar.
  void onTapPause() {
    final config = game.context?.config.debounce;
    final threshold = config?.pauseButtonMs ?? 500;

    if (!_debounce(_lastPauseTap, threshold)) return;

    _lastPauseTap = DateTime.now().millisecondsSinceEpoch;
    game.eventBus.emit(GameEvent.pause);
  }

  /// Chamado quando o jogador toca no botão de retomar.
  void onTapResume() {
    final config = game.context?.config.debounce;
    final threshold = config?.pauseButtonMs ?? 500;

    if (!_debounce(_lastResumeTap, threshold)) return;

    _lastResumeTap = DateTime.now().millisecondsSinceEpoch;
    game.eventBus.emit(GameEvent.resume);
  }

  /// Chamado quando o jogador toca no botão de reiniciar.
  void onTapRestart() {
    final config = game.context?.config.debounce;
    final threshold = config?.pauseButtonMs ?? 500;

    if (!_debounce(_lastRestartTap, threshold)) return;

    _lastRestartTap = DateTime.now().millisecondsSinceEpoch;
    game.eventBus.emit(GameEvent.restart);
  }
}
