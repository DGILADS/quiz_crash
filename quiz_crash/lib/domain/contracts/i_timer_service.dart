/// Contrato para o temporizador de cada rodada de perguntas.
///
/// Gerencia uma contagem regressiva com suporte a pausa/retomada.
/// A implementação real ([TimerServiceImpl]) acumula `dt` em um
/// contador interno e calcula `remaining` como `limit - elapsed`.
/// O mock ([MockTimerService]) decrementa diretamente o valor restante.
///
/// O aviso de tempo crítico (`isWarning`) dispara quando restam 5
/// segundos ou menos, sinalizando para a UI mostrar efeito de urgência.
abstract class ITimerService {
  /// Reinicia o temporizador com um novo limite de [seconds] segundos.
  ///
  /// Zera o tempo decorrido, define o novo limite e sai do estado de
  /// pausa (se estiver pausado).
  void reset(double seconds);

  /// Avança o temporizador em [dt] segundos.
  ///
  /// Não faz nada se o temporizador estiver pausado. O `dt` já vem
  /// limitado (clampado) pela camada de game loop para evitar saltos.
  void tick(double dt);

  /// Pausa a contagem regressiva.
  ///
  /// Chamadas a [tick] são ignoradas até que [resume] seja invocado.
  void pause();

  /// Retoma a contagem regressiva após uma pausa.
  void resume();

  /// Tempo restante em segundos (nunca negativo).
  double get remaining;

  /// Limite total de tempo da rodada atual em segundos.
  double get limit;

  /// `true` quando o tempo restante chega a zero.
  bool get isExpired;

  /// `true` quando restam 5 segundos ou menos (e ainda há tempo).
  ///
  /// Usado pela UI para trocar a cor do timer e tocar som de tique-taque.
  bool get isWarning;
}
