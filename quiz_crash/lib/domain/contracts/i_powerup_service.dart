import 'dart:math' show Random;

import 'package:quiz_crash/domain/enums/power_up_type.dart';

/// Contrato do sistema de power-ups.
///
/// Mantém o **inventário** (quantos de cada tipo o jogador possui) e os
/// **efeitos ativos** (escudo, câmera-lenta, pontos dobrados). É consultado
/// pelo loop de jogo (fator de tempo do meteoro/cronômetro, multiplicador de
/// pontos, escudo) e pela HUD (inventário e estado dos efeitos).
///
/// O estado é por-partida: [reset] limpa tudo ao iniciar uma nova partida.
/// A implementação real está em `PowerUpServiceImpl`; em testes basta um
/// fake ou a própria impl (sem dependências de Flutter).
abstract class IPowerUpService {
  /// Reinicia inventário e efeitos para uma nova partida.
  void reset();

  // ── Inventário ───────────────────────────────────────────────────────────

  /// Quantos power-ups do [type] o jogador tem disponíveis.
  int countOf(PowerUpType type);

  /// Concede um power-up do [type] ao inventário.
  void grant(PowerUpType type);

  /// Com probabilidade [PowerUpConfig.spawnChance], concede um power-up
  /// aleatório. Retorna o tipo concedido, ou `null` se nada foi concedido.
  ///
  /// [rng] é injetável para testes determinísticos.
  PowerUpType? maybeGrant(Random rng);

  /// Ativa o power-up do [type] se houver no inventário. Retorna `true` se
  /// ativado (e o efeito passa a valer), `false` se o inventário está vazio.
  bool activate(PowerUpType type);

  // ── Loop / efeitos ────────────────────────────────────────────────────────

  /// Avança os temporizadores de efeitos com [dt] real (segundos).
  void tick(double dt);

  /// Fator de tempo aplicado a meteoro e cronômetro (1.0 normal; menor durante
  /// a câmera-lenta).
  double get timeScale;

  /// Multiplicador de pontos aplicado ao próximo acerto (1 ou 2).
  int get pointsMultiplier;

  /// Consome um acerto da janela de "Pontos 2×" (chamado após pontuar).
  void onCorrectAnswer();

  /// Se um escudo está ativo no momento.
  bool get shieldActive;

  /// Consome o escudo se ativo (na colisão do meteoro). Retorna `true` se
  /// um escudo foi consumido — nesse caso o impacto deve ser anulado.
  bool consumeShield();

  // ── Estado para a HUD ─────────────────────────────────────────────────────

  /// Segundos restantes de câmera-lenta (0 se inativa).
  double get slowMoRemaining;

  /// Acertos restantes com pontos dobrados (0 se inativo).
  int get doublePointsRemaining;
}
