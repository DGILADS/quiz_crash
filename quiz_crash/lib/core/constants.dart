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

/// Constantes de posicionamento e dimensão da Terra.
///
/// A Terra é desenhada como uma elipse na parte inferior da tela.
/// Estes valores são usados pelo [EarthComponent] para posicionamento
/// e detecção de colisão com meteoros.
class EarthConstants {
  EarthConstants._();

  // Posição Y do topo da Terra (subida para liberar espaço inferior ao quiz).
  static const double earthY = 320;
  // Largura total da Terra (dobrada para o novo sprite animado).
  static const double earthWidth = 400;
  // Altura total da Terra (dobrada para o novo sprite animado).
  static const double earthHeight = 200;
}

/// Constantes de posicionamento e dimensão dos meteoros.
///
/// Meteoros spawnam acima do topo da tela ([spawnY] negativo)
/// e descem em direção à Terra. O [MeteorComponent] usa estes
/// valores para posicionamento inicial e hitbox.
class MeteorConstants {
  MeteorConstants._();

  // Largura do hitbox do meteoro (quadrado, para colisão simples).
  static const double meteorWidth = 64;
  // Altura do hitbox do meteoro.
  static const double meteorHeight = 64;
  // Y de spawn: acima do topo da tela para entrar suavamente no viewport.
  static const double spawnY = -50;
}
