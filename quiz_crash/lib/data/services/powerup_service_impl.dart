import 'dart:math' show Random;

import 'package:quiz_crash/domain/contracts/i_powerup_service.dart';
import 'package:quiz_crash/domain/entities/game_config.dart' show PowerUpConfig;
import 'package:quiz_crash/domain/enums/power_up_type.dart';

/// Implementação do [IPowerUpService].
///
/// Estado por-partida (limpo em [reset]):
///  - `_inventory`: quantidade disponível de cada tipo.
///  - `_slowMoTimer`: segundos restantes de câmera-lenta.
///  - `_doublePoints`: acertos restantes com pontos dobrados.
///  - `_shieldActive`: se um escudo está armado.
///
/// Os parâmetros (chance, durações) vêm de [PowerUpConfig].
class PowerUpServiceImpl implements IPowerUpService {
  final PowerUpConfig _config;

  PowerUpServiceImpl(this._config);

  final Map<PowerUpType, int> _inventory = {
    for (final t in PowerUpType.values) t: 0,
  };

  double _slowMoTimer = 0;
  int _doublePoints = 0;
  bool _shieldActive = false;

  @override
  void reset() {
    for (final t in PowerUpType.values) {
      _inventory[t] = 0;
    }
    _slowMoTimer = 0;
    _doublePoints = 0;
    _shieldActive = false;
  }

  // ── Inventário ───────────────────────────────────────────────────────────

  @override
  int countOf(PowerUpType type) => _inventory[type] ?? 0;

  @override
  void grant(PowerUpType type) {
    _inventory[type] = (_inventory[type] ?? 0) + 1;
  }

  @override
  PowerUpType? maybeGrant(Random rng) {
    if (rng.nextDouble() >= _config.spawnChance) return null;
    final type = PowerUpType.values[rng.nextInt(PowerUpType.values.length)];
    grant(type);
    return type;
  }

  @override
  bool activate(PowerUpType type) {
    final available = _inventory[type] ?? 0;
    if (available <= 0) return false;
    _inventory[type] = available - 1;

    switch (type) {
      case PowerUpType.shield:
        _shieldActive = true;
      case PowerUpType.slowMo:
        _slowMoTimer = _config.slowMoSeconds;
      case PowerUpType.doublePoints:
        _doublePoints = _config.doublePointsAnswers;
    }
    return true;
  }

  // ── Loop / efeitos ────────────────────────────────────────────────────────

  @override
  void tick(double dt) {
    if (_slowMoTimer > 0) {
      _slowMoTimer = (_slowMoTimer - dt).clamp(0.0, _config.slowMoSeconds);
    }
  }

  @override
  double get timeScale => _slowMoTimer > 0 ? _config.slowMoFactor : 1.0;

  @override
  int get pointsMultiplier => _doublePoints > 0 ? 2 : 1;

  @override
  void onCorrectAnswer() {
    if (_doublePoints > 0) _doublePoints--;
  }

  @override
  bool get shieldActive => _shieldActive;

  @override
  bool consumeShield() {
    if (!_shieldActive) return false;
    _shieldActive = false;
    return true;
  }

  // ── Estado para a HUD ─────────────────────────────────────────────────────

  @override
  double get slowMoRemaining => _slowMoTimer;

  @override
  int get doublePointsRemaining => _doublePoints;
}
