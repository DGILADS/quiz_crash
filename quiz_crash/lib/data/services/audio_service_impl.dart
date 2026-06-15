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
    'correct.mp3',
    'wrong.mp3',
    'explosion.mp3',
    'gameover.mp3',
    'phaseup.mp3',
    'tick.mp3',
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
  void playCorrect() => _safePlay('correct.mp3');

  @override
  void playWrong() => _safePlay('wrong.mp3');

  @override
  void playExplosion() => _safePlay('explosion.mp3');

  @override
  void playGameOver() => _safePlay('gameover.mp3');

  @override
  void playPhaseUp() => _safePlay('phaseup.mp3');

  @override
  void playTick() => _safePlay('tick.mp3');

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
