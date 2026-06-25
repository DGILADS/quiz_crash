/// Conquistas desbloqueáveis, avaliadas ao fim de cada partida.
///
/// Cada conquista tem uma [key] estável (persistida), um [title], uma
/// [description] e um [icon] (emoji) exibidos na tela de fim de partida e no
/// painel de conquistas. As regras de desbloqueio vivem no
/// `IMetaProgressService`, a partir das estatísticas finais da partida.
enum Achievement {
  firstGame('first_game', 'Primeira Queda', 'Jogue sua primeira partida', '🚀'),
  streak5('streak_5', 'Em Chamas', 'Alcance um combo de 5 acertos', '🔥'),
  score5000('score_5000', 'Pontuador', 'Faça 5.000 pontos numa partida', '💯'),
  reachPhase5('reach_phase_5', 'Sobrevivente', 'Chegue à fase 5', '🛰️'),
  sharpshooter(
      'sharpshooter', 'Perfeição', 'Termine sem errar (10+ perguntas)', '🎯');

  final String key;
  final String title;
  final String description;
  final String icon;

  const Achievement(this.key, this.title, this.description, this.icon);

  /// Busca uma conquista pela [key] persistida, ou `null` se desconhecida.
  static Achievement? fromKey(String key) {
    for (final a in Achievement.values) {
      if (a.key == key) return a;
    }
    return null;
  }
}
