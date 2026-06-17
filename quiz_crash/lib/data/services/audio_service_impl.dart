import 'package:flame_audio/flame_audio.dart' show FlameAudio;
import 'package:flutter/foundation.dart' show debugPrint;

import 'package:quiz_crash/domain/contracts/i_audio_service.dart';

/// Serviço de áudio real que usa [FlameAudio] para tocar efeitos sonoros.
///
/// Os assets de áudio são pré-carregados em [preload] para playback com
/// baixa latência. O áudio é **totalmente opcional**: se um arquivo .wav
/// estiver ausente, um log de debug é emitido mas nenhuma exceção é
/// lançada — o jogo continua silenciosamente. Cada método de play delega
/// para [_safePlay], que envolve [FlameAudio.play] em try/catch.
class AudioServiceImpl implements IAudioService {
  /// Lista de arquivos de áudio esperados em assets/audio/.
  static const List<String> _assets = [
    'sfx_correct_answer.wav',
    'sfx_wrong_answer.wav',
    'sfx_meteor_explosion.wav',
    'sfx_game_over.wav',
    'sfx_phase_complete.wav',
    'sfx_countdown.wav',
  ];

  bool _loaded = false;

  /// Pré-carrega todos os assets de áudio no cache do FlameAudio.
  ///
  /// Idempotente: se já carregou ([_loaded] == true), retorna imediatamente.
  /// Falhas de carregamento (ex: arquivo ausente) são logadas mas não
  /// interrompem o jogo — áudio é opcional.
  @override
  Future<void> preload() async {
    if (_loaded) return;
    try {
      await FlameAudio.audioCache.loadAll(_assets);
      _loaded = true;
    } catch (e) {
      debugPrint('AudioServiceImpl.preload: $e');
      // Não-fatal — jogo continua sem áudio.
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

  /// Toca um asset de áudio com degradação graciosa.
  ///
  /// Envolve [FlameAudio.play] em try/catch para que assets ausentes ou
  /// falhas do sistema de áudio não crasham o jogo — apenas logam.
  void _safePlay(String asset) {
    try {
      FlameAudio.play(asset);
    } catch (e) {
      debugPrint('AudioServiceImpl._safePlay($asset): $e');
    }
  }
}
