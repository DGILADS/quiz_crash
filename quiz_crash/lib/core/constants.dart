/// Constantes globais do jogo — dimensões da tela e título.
///
/// Valores fixos usados pelo FlameGame para configurar o viewport
/// e pelo MaterialApp para a barra de título.
class GameConstants {
  GameConstants._();

  // Largura lógica do canvas do jogo (800px = 16:9 com 600 de altura).
  static const double gameWidth = 800;
  // Altura lógica do canvas do jogo.
  static const double gameHeight = 600;
  // Título exibido na barra do app e usado como fallback em overlays.
  static const String title = 'Quiz Crash';
}

/// Constantes de posicionamento, dimensão e colisão visual da Terra.
///
/// A Terra é desenhada como um arco fino na parte inferior da tela
/// (spritesheet 100×100 por frame, renderizado em 400×200). O topo do
/// bounding box ([earthY]) está em y=320, mas o arco visível da Terra
/// só começa em y=21 do sprite (362 lógicos) — as linhas y=1 a y=19
/// são apenas 1 pixel de largura (praticamente invisíveis).
///
/// A colisão usa [earthVisualTop] em vez de [earthY] para que o meteoro
/// colida com o arco visível da Terra, não com a borda transparente.
class EarthConstants {
  EarthConstants._();

  // Posição Y do topo do bounding box da Terra.
  static const double earthY = 320;
  // Largura total do bounding box da Terra.
  static const double earthWidth = 400;
  // Altura total do bounding box da Terra.
  static const double earthHeight = 200;

  /// Posição Y (lógica) do topo do arco visível da Terra — onde o
  /// sprite tem largura substancial (≥80% do frame). Corresponde a
  /// y=21 no frame original (100×100), com escala vertical 2×.
  static const double earthVisualTop = 362;
}

/// Constantes de posicionamento, dimensão e colisão visual dos meteoros.
///
/// Meteoros spawnam acima do topo da tela ([spawnY] negativo)
/// e descem em direção à Terra. O [MeteorComponent] usa estes
/// valores para posicionamento inicial e hitbox.
///
/// A colisão usa a borda inferior do bounding box do meteoro em vez do
/// centro, já que a área visível se estende até muito próximo da borda
/// (≤2px de margem para o sprite pequeno, <1px para o grande).
class MeteorConstants {
  MeteorConstants._();

  // Largura do hitbox do meteoro (quadrado, para colisão simples).
  static const double meteorWidth = 64;
  // Altura do hitbox do meteoro.
  static const double meteorHeight = 64;
  // Y de spawn: acima do topo da tela para entrar suavamente no viewport.
  static const double spawnY = -50;

  /// Distância do centro do meteoro até a borda inferior do bounding box.
  /// Equivale a [meteorHeight] / 2.
  static double get halfHeight => meteorHeight / 2;
}
