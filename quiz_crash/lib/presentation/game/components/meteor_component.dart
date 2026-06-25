import 'dart:math' show Random;
import 'dart:ui'
    show BlurStyle, Canvas, Color, ColorFilter, MaskFilter, Offset, Paint, BlendMode;

import 'package:flame/components.dart'
    show Anchor, HasGameReference, PositionComponent;
import 'package:flame/extensions.dart' show Vector2;
import 'package:flame/sprite.dart' show Sprite;
import 'package:flutter/scheduler.dart' show SchedulerBinding;

import 'package:quiz_crash/core/app_colors.dart' show AppColors;
import 'package:quiz_crash/core/constants.dart'
    show EarthConstants, MeteorConstants;
import 'package:quiz_crash/domain/entities/meteor.dart' show Meteor;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Estados possíveis do ciclo de vida do meteoro.
///
/// Elimina as combinações inválidas das flags booleanas anteriores
/// (_isDestroying + _isCollided) e torna o fluxo de estado explícito.
enum MeteorState {
  /// Descendo normalmente — física e detecção de colisão ativas.
  falling,

  /// Destruído por acerto do jogador — congelado, aguardando remoção.
  /// A hitbox está inativa; nenhum evento será emitido.
  destroyed,

  /// Colidiu com a Terra ou teve o timer esgotado — congelado, evento
  /// já emitido. Impede dupla emissão de [GameEvent.gameOver].
  collided,
}

/// Componente visual do meteoro em queda.
///
/// Spawna no topo do canvas ([MeteorConstants.spawnY]) e desce em direção
/// à Terra com velocidade crescente conforme a fase. A trajetória é
/// puramente vertical (eixo Y) com offset de tremor (`_shakeOffset`) nos
/// eixos X e Y quando o jogador erra uma resposta.
///
/// **Física:** `meteor.y += meteor.speed * dt` — quanto maior a fase,
/// maior a velocidade. A colisão com a Terra é detectada quando o centro
/// do meteoro atinge `EarthConstants.earthY`, emitindo [GameEvent.gameOver].
/// A posição X é clampada para manter o meteoro sempre dentro da área
/// visível da tela, mesmo durante o tremor de erro.
///
/// **Render:** sprite carregado via [Sprite.load] e renderizado no [Canvas]
/// com [ColorFilter] aplicado conforme a fase (cinza → laranja → vermelho
/// → laranja profundo → branco). Fases 1-3 usam sprite pequeno; fases 4+
/// usam sprite grande.
class MeteorComponent extends PositionComponent
    with HasGameReference<QuizCrashGame> {
  /// Entidade de domínio com os dados do meteoro (posição, velocidade, fase).
  final Meteor meteor;

  // Paint com ColorFilter — a cor real é aplicada em _applyPhaseColor().
  final Paint _paint = Paint()
    ..color = const Color(0xFF808080)
    ..isAntiAlias = true;

  // Paint do halo de brilho desenhado atrás do meteoro. A cor (da fase) e
  // a opacidade/raio são recalculados por frame conforme a aproximação.
  final Paint _glowPaint = Paint()..isAntiAlias = true;

  /// Cor do brilho — acompanha a cor da fase aplicada em [_applyPhaseColor].
  Color _glowColor = const Color(0xFF9E9E9E);

  /// Fator que converte velocidade (px/s) em rotação (rad/s). Dá ao meteoro
  /// um giro perceptível que acelera nas fases mais rápidas.
  static const double _rotationFactor = 0.02;

  Sprite? _sprite;
  Sprite? _spriteSmall;
  Sprite? _spriteLarge;

  /// Estado atual do meteoro — controla quais operações são permitidas
  /// no update(). Substituiu os booleans _isDestroying e _isCollided.
  MeteorState _state = MeteorState.falling;

  // Controle de tremor — ativado quando o jogador erra uma resposta.
  bool _shaking = false;
  double _shakeTimer = 0;
  final Vector2 _shakeOffset = Vector2.zero();
  final Random _shakeRng = Random();

  /// Construtor que define posição e size imediatamente, sem depender
  /// de onLoad (que é async e pode levar frames para completar).
  /// Isso garante que o meteoro apareça na posição correta desde o
  /// primeiro frame em que é adicionado ao mundo.
  MeteorComponent({required this.meteor})
      : super(
          position: Vector2(meteor.x, meteor.y),
          size: Vector2(MeteorConstants.meteorWidth, MeteorConstants.meteorHeight),
        );

  @override
  Future<void> onLoad() async {
    anchor = Anchor.center;
    final results = await Future.wait([
      Sprite.load('meteor_small.png'),
      Sprite.load('meteor_large.png'),
    ]);
    _spriteSmall = results[0];
    _spriteLarge = results[1];
    _applyPhaseColor(meteor.phase);
  }

  @override
  void update(double dt) {
    // Pausado, colidiu ou em destruição: não atualiza posição nem física.
    if (game.isPaused || _state != MeteorState.falling) return;

    // Limita dt a 1/30s para evitar que o meteoro atravesse a tela num
    // único frame durante lag spikes, retorno de pausa, ou primeiro frame
    // após carregamento — garante que o meteoro seja sempre visível.
    dt = dt.clamp(0.0, 1.0 / 30.0);

    // Mecânica de tremor — ativada ao errar resposta, dura 300ms.
    if (_shaking) {
      _shakeTimer -= dt;
      if (_shakeTimer <= 0) {
        _shaking = false;
        _shakeOffset.setValues(0, 0);
      } else {
        _shakeOffset.setValues(
          (_shakeRng.nextDouble() - 0.5) * 10,
          (_shakeRng.nextDouble() - 0.5) * 10,
        );
      }
    }

    // Move o meteoro para baixo: velocidade × delta time × fator de tempo.
    // O fator (câmera-lenta) é o mesmo aplicado ao cronômetro no PlayingState,
    // mantendo a trajetória sincronizada com o tempo restante.
    final timeScale = game.context?.powerupService.timeScale ?? 1.0;
    meteor.y += meteor.speed * dt * timeScale;
    position
      ..x = meteor.x + _shakeOffset.x
      ..y = meteor.y + _shakeOffset.y;

    // Giro contínuo proporcional à velocidade — mais rápido nas fases altas.
    angle += meteor.speed * _rotationFactor * dt;

    // Cresce levemente conforme se aproxima da Terra (sensação de perigo).
    final p = _approachProgress();
    scale.setValues(1.0 + 0.18 * p, 1.0 + 0.18 * p);

    // Garante que o meteoro permaneça dentro da área visível horizontalmente,
    // mesmo durante o tremor de erro que pode empurrá-lo para fora da tela.
    // Usa game.size.x em vez de GameConstants.gameWidth para ser responsivo
    // ao tamanho real da viewport.
    position.x = position.x.clamp(
      MeteorConstants.meteorWidth / 2,
      game.size.x - MeteorConstants.meteorWidth / 2,
    );

    // Colisão visual com a Terra: a borda inferior do bounding box do
    // meteoro atinge o topo do arco visível da Terra ([earthVisualTop]).
    // Usa-se o bounding box inferior (centro + halfHeight) em vez do
    // centro porque a área visível do meteoro se estende até muito
    // próximo da borda do sprite (<2px de margem).
    // A guarda [_isCollided] impede emissão duplicada de GameEvent.gameOver
    // no mesmo frame (ex: meteoro colide e timer expira simultaneamente).
    final meteorBottom = meteor.y + MeteorConstants.halfHeight;
    if (meteorBottom >= EarthConstants.earthVisualTop) {
      // Power-up Escudo: anula um impacto. Devolve o meteoro ao topo e
      // continua a partida em vez de emitir gameOver.
      final shielded = game.context?.powerupService.consumeShield() ?? false;
      if (shielded) {
        meteor.y = MeteorConstants.spawnY;
        position.y = meteor.y;
        angle = 0;
        game.context?.audioService.playPowerUp();
        // Flash diferido — showOverlay não pode rodar durante o update().
        SchedulerBinding.instance.addPostFrameCallback((_) {
          game.flashScreen(AppColors.accent);
        });
        return;
      }
      _state = MeteorState.collided;
      meteor.hasCollided = true;
      game.eventBus.emit(GameEvent.gameOver);
    }
  }

  /// Interrompe a descida do meteoro (usado quando o jogador acerta a
  /// pergunta e o meteoro vai ser removido). Congela posição e desativa
  /// colisões para o próximo frame.
  void freeze() {
    _state = MeteorState.destroyed;
    meteor.hasCollided = true;
  }

  /// Limpa referências internas ao ser removido do jogo.
  /// Garante que o sprite seja liberado e evita que callbacks pendentes
  /// tentem renderizar um componente já removido.
  @override
  void onRemove() {
    _sprite = null;
    _spriteSmall = null;
    _spriteLarge = null;
    super.onRemove();
  }

  /// Reinicia o meteoro para uma nova rodada: redefine posição X, volta ao
  /// topo ([MeteorConstants.spawnY]), atualiza velocidade e fase, e
  /// reaplica a cor do sprite conforme a nova fase.
  void reset(double x, double speed, int phase) {
    _state = MeteorState.falling;
    meteor.x = x;
    meteor.y = MeteorConstants.spawnY;
    meteor.speed = speed;
    meteor.phase = phase;
    meteor.hasCollided = false;
    position.setValues(x, MeteorConstants.spawnY);
    _applyPhaseColor(phase);
  }

  /// Ativa o efeito de tremor do meteoro por 300ms.
  ///
  /// Disparado quando o jogador erra uma resposta — o offset aleatório
  /// nos eixos X e Y dá feedback visual de "dano".
  void shake() {
    _shaking = true;
    _shakeTimer = 0.3;
  }

  /// Aplica a cor do meteoro conforme a fase e seleciona o sprite adequado.
  ///
  /// Fases 1-3 usam sprite pequeno; fases 4+ usam sprite grande.
  /// A cor é aplicada via [ColorFilter.mode] com [BlendMode.srcATop].
  void _applyPhaseColor(int phase) {
    final color = switch (phase) {
      1 => const Color(0xFF9E9E9E), // cinza
      2 => const Color(0xFFFF9800), // laranja
      3 => const Color(0xFFF44336), // vermelho
      4 => const Color(0xFFFF5722), // laranja profundo
      _ => const Color(0xFFFFFFFF), // branco (fase 5+)
    };
    _paint.colorFilter = ColorFilter.mode(color, BlendMode.srcATop);
    _glowColor = color;
    _sprite = phase <= 3 ? _spriteSmall : _spriteLarge;
  }

  /// Progresso (0.0–1.0) da queda: 0 no spawn, 1 ao tocar a Terra.
  /// Usado para intensificar brilho e escala conforme o meteoro se aproxima.
  double _approachProgress() {
    final double target =
        EarthConstants.earthVisualTop - MeteorConstants.halfHeight;
    final double span = target - MeteorConstants.spawnY;
    if (span <= 0) return 0;
    return ((meteor.y - MeteorConstants.spawnY) / span).clamp(0.0, 1.0);
  }

  /// Renderiza o halo de brilho e o sprite do meteoro no [Canvas].
  ///
  /// O [Sprite.render] desenha diretamente no Canvas — sem uso de
  /// [SpriteComponent] filho. O halo é desenhado primeiro (atrás), com
  /// opacidade e raio crescentes conforme [_approachProgress].
  @override
  void render(Canvas canvas) {
    final p = _approachProgress();

    // Halo de brilho borrado atrás do meteoro — intensifica na aproximação.
    _glowPaint
      ..color = _glowColor.withValues(alpha: 0.18 + 0.45 * p)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 + 14 * p);
    final center = Offset(size.x / 2, size.y / 2);
    canvas.drawCircle(center, size.x * (0.42 + 0.22 * p), _glowPaint);

    _sprite?.render(canvas, size: size, overridePaint: _paint);
  }
}
