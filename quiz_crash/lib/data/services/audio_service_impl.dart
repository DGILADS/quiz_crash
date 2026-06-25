import 'package:flame_audio/flame_audio.dart' show FlameAudio;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hive/hive.dart' show Hive;

import 'package:quiz_crash/domain/contracts/i_audio_service.dart';

/// Faixas de música de fundo (BGM) por contexto de jogo.
enum _MusicTrack { menu, gameplay, gameOver }

/// Serviço de áudio real que usa [FlameAudio] para tocar efeitos sonoros
/// (SFX) e música de fundo em loop (BGM).
///
/// Os assets são pré-carregados em [preload] para playback com baixa
/// latência. O áudio é **totalmente opcional**: se um arquivo estiver
/// ausente, um log de debug é emitido mas nenhuma exceção é lançada — o
/// jogo continua silenciosamente. Cada chamada delega para um wrapper
/// (`_safePlay` / `_safeBgm`) que envolve a API do FlameAudio em try/catch.
///
/// O estado de mute é persistido na box `preferences` do Hive, de modo que
/// a preferência do jogador sobrevive entre sessões.
class AudioServiceImpl implements IAudioService {
  /// SFX (efeitos curtos) esperados em assets/audio/.
  static const List<String> _sfxAssets = [
    'sfx_correct_answer.wav',
    'sfx_wrong_answer.wav',
    'sfx_meteor_explosion.wav',
    'sfx_game_over.wav',
    'sfx_phase_complete.wav',
    'sfx_countdown.wav',
    'sfx_button_click.wav',
    'sfx_streak.wav',
    'sfx_powerup.wav',
  ];

  /// BGM (música em loop) esperada em assets/audio/.
  static const Map<_MusicTrack, String> _musicAssets = {
    _MusicTrack.menu: 'bgm_menu.ogg',
    _MusicTrack.gameplay: 'bgm_gameplay_01.ogg',
    _MusicTrack.gameOver: 'bgm_game_over.ogg',
  };

  /// Chave da preferência de mute na box `preferences` do Hive.
  static const String _muteKey = 'audio_muted';

  bool _loaded = false;

  /// Faixa de BGM tocando no momento (ou que deveria tocar) — usada para
  /// retomar a música correta ao desativar o mute.
  _MusicTrack? _currentTrack;

  /// Estado de mute em memória, hidratado de [Hive] em [preload].
  bool _muted = false;

  // ── Ciclo de vida ──────────────────────────────────────────────────────

  @override
  Future<void> preload() async {
    // Hidrata a preferência de mute persistida antes de qualquer playback.
    _muted = _readMutedPreference();

    if (_loaded) return;
    try {
      await FlameAudio.audioCache.loadAll([
        ..._sfxAssets,
        ..._musicAssets.values,
      ]);
      _loaded = true;
    } catch (e) {
      debugPrint('AudioServiceImpl.preload: $e');
      // Não-fatal — jogo continua sem áudio.
    }
  }

  // ── SFX ────────────────────────────────────────────────────────────────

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

  @override
  void playButtonClick() => _safePlay('sfx_button_click.wav');

  @override
  void playStreakUp() => _safePlay('sfx_streak.wav');

  @override
  void playPowerUp() => _safePlay('sfx_powerup.wav');

  // ── BGM ──────────────────────────────────────────────────────────────────

  @override
  void playMenuMusic() => _playTrack(_MusicTrack.menu);

  @override
  void playGameplayMusic() => _playTrack(_MusicTrack.gameplay);

  @override
  void playGameOverMusic() => _playTrack(_MusicTrack.gameOver);

  @override
  void pauseMusic() => _safeBgm(() => FlameAudio.bgm.pause());

  @override
  void resumeMusic() {
    if (_muted) return;
    _safeBgm(() => FlameAudio.bgm.resume());
  }

  @override
  void stopMusic() {
    _currentTrack = null;
    _safeBgm(() => FlameAudio.bgm.stop());
  }

  // ── Mute ──────────────────────────────────────────────────────────────────

  @override
  bool get isMuted => _muted;

  @override
  void setMuted(bool muted) {
    if (_muted == muted) return;
    _muted = muted;
    _writeMutedPreference(muted);

    if (muted) {
      // Silencia imediatamente parando a música; SFX já viram no-op via guarda.
      _safeBgm(() => FlameAudio.bgm.stop());
    } else if (_currentTrack != null) {
      // Retoma a faixa contextual que estava ativa antes do mute.
      final track = _currentTrack!;
      _currentTrack = null; // força replay em _playTrack
      _playTrack(track);
    }
  }

  @override
  bool toggleMuted() {
    setMuted(!_muted);
    return _muted;
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Inicia uma faixa de BGM em loop, evitando reiniciar a mesma faixa.
  void _playTrack(_MusicTrack track) {
    if (_currentTrack == track) return; // já tocando esta faixa
    _currentTrack = track;
    if (_muted) return; // mantém a faixa-alvo registrada para o unmute

    final asset = _musicAssets[track];
    if (asset == null) return;
    _safeBgm(() => FlameAudio.bgm.play(asset, volume: 0.6));
  }

  /// Toca um SFX com degradação graciosa. No-op quando silenciado.
  void _safePlay(String asset) {
    if (_muted) return;
    try {
      FlameAudio.play(asset);
    } catch (e) {
      debugPrint('AudioServiceImpl._safePlay($asset): $e');
    }
  }

  /// Executa uma operação de BGM protegida por try/catch.
  void _safeBgm(void Function() op) {
    try {
      op();
    } catch (e) {
      debugPrint('AudioServiceImpl._safeBgm: $e');
    }
  }

  /// Lê a preferência de mute do Hive. Defensivo: se a box não estiver
  /// aberta (ex: contexto de teste sem Hive), assume não-silenciado.
  bool _readMutedPreference() {
    try {
      if (Hive.isBoxOpen('preferences')) {
        return Hive.box('preferences').get(_muteKey, defaultValue: false)
            as bool;
      }
    } catch (e) {
      debugPrint('AudioServiceImpl._readMutedPreference: $e');
    }
    return false;
  }

  /// Persiste a preferência de mute no Hive (fire-and-forget, defensivo).
  void _writeMutedPreference(bool muted) {
    try {
      if (Hive.isBoxOpen('preferences')) {
        // ignore: discarded_futures
        Hive.box('preferences').put(_muteKey, muted);
      }
    } catch (e) {
      debugPrint('AudioServiceImpl._writeMutedPreference: $e');
    }
  }
}
