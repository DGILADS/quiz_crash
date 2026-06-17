/// Representa um meteoro que cai em direção à Terra.
///
/// Entidade mutável — posição e estado de colisão são atualizados a cada frame
/// pelo loop do jogo. Não é imutável como os demais entities porque o estado
/// visual (x, y, hasCollided) precisa ser modificado em tempo real.
///
/// A velocidade aumenta conforme a [phase] atual (definida pelo PhaseConfig).
/// Quando colide com a Terra, [hasCollided] é setado para true e o meteoro
/// para de ser processado até ser resetado.
class Meteor {
  /// Velocidade de queda em px/s. Aumenta a cada fase.
  double speed;
  /// Posição horizontal (0 = esquerda, screen.width = direita).
  double x;
  /// Posição vertical. y < 0 = acima da tela (spawn), y > screen.height = passou da Terra.
  double y;
  /// Fase atual do jogo — determina a dificuldade e velocidade.
  int phase;
  /// Se true, o meteoro já colidiu com a Terra e deve ser ignorado até reset.
  bool hasCollided;

  Meteor({
    this.speed = 50,
    this.x = 0,
    this.y = -50, // Spawn acima da tela — o meteoro "surge" e desce.
    this.phase = 1,
    this.hasCollided = false,
  });

  /// Reinicia o meteoro para a posição de spawn (topo da tela) e limpa colisão.
  /// Usado após uma colisão ou quando o meteoro sai da tela.
  void reset() {
    y = -50;
    hasCollided = false;
  }
}
