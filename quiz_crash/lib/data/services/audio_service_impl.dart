import 'package:flame_audio/flame_audio.dart' show FlameAudio;
import 'package:flutter/foundation.dart' show debugPrint;

import 'package:quiz_crash/domain/contracts/i_audio_service.dart';

/// Real audio service that uses [FlameAudio] to play sound effects.
///
/// Audio assets are loaded in [preload] so they are ready for low-latency
/// playback. If an asset file is missing, a warning is printed but no
/// exception is thrown (each play method has a local try/catch).
class AudioServiceImpl implements IAudioService {
  static const List<String> _assets = [
    'sfx_correct_answer.wav',
    'sfx_wrong_answer.wav',
    'sfx_meteor_explosion.wav',
    'sfx_game_over.wav',
    'sfx_phase_complete.wav',
    'sfx_countdown.wav',
  ];

  bool _loaded = false;

  @override
  Future<void> preload() async {
    if (_loaded) return;
    try {
      await FlameAudio.audioCache.loadAll(_assets);
      _loaded = true;
    } catch (e) {
      debugPrint('AudioServiceImpl.preload: $e');
      // Non-fatal — game continues without audio.
    }
  }

  @override
  void playCorrect() => _safePlay('sfx_correct_answer.wav');

  @override
  void playWrong() => _safePlay('sfx_wrong_answer.wav');

  @override
  void playExplosion() => _safePlay('sfx_meteor_explosion.wav');

  @override
  void playGameOver() => _safePlay('sfx_game_over.wav');

  @override
  void playPhaseUp() => _safePlay('sfx_phase_complete.wav');

  @override
  void playTick() => _safePlay('sfx_countdown.wav');

  /// Calls [FlameAudio.play] inside a try/catch so missing assets or
  /// audio-system failures degrade gracefully.
  void _safePlay(String asset) {
    try {
      FlameAudio.play(asset);
    } catch (e) {
      debugPrint('AudioServiceImpl._safePlay($asset): $e');
    }
  }
}
