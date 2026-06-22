import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';

/// Contrato base da máquina de estados do jogo.
///
/// Toda fase do ciclo de vida do QuizCrash (carregamento, menu, partida,
/// pausa, game-over e erro) é representada por uma implementação desta
/// interface. O game loop delega para o estado atual via [update], e as
/// transições ocorrem através de [GameEvent]s validados por [canTransitionTo].
///
/// As transições são roteadas por [QuizCrashGame._processEvent], que drena
/// a fila FIFO do [GameEventBus] a cada frame. Nenhum estado chama outro
/// diretamente — toda mudança passa pelo barramento de eventos.
///
/// Fluxo completo da máquina de estados:
///   Loading → Menu → Playing ⇄ Paused → GameOver
///                                        ↳ Menu (quit)
///                              ↘ Win → Loading (restart)
///                                      ↳ Menu (quit)
///   Loading → Error (falha de carregamento)
///   Error → Loading (retry via loaded)
///
/// A renderização é delegada ao Flame (componentes Canvas e overlays).
abstract class IGameState {
  /// Chamado uma vez quando este estado se torna ativo.
  ///
  /// Inicializa recursos, exibe overlays e dispara lógicas assíncronas
  /// (ex: carregamento de perguntas no [LoadingState]).
  void enter(QuizCrashGame game);

  /// Chamado uma vez ao sair deste estado, antes do próximo [enter].
  ///
  /// Remove overlays, libera componentes Flame e persiste snapshots
  /// necessários para o próximo estado (ex: posição do meteoro para
  /// a explosão no [GameOverState]).
  void exit(QuizCrashGame game);

  /// Atualização por frame.
  ///
  /// [dt] é o delta time em segundos (já limitado pelo cappedDt no
  /// [PlayingState] para evitar spikes de física).
  void update(double dt, QuizCrashGame game);

  /// Indica se este estado permite transição com o [event] recebido.
  ///
  /// Retornar `false` faz a máquina de estados registrar um warning e
  /// ignorar o evento. Cada estado consome apenas os eventos que lhe
  /// dizem respeito; os demais são descartados silenciosamente.
  bool canTransitionTo(GameEvent event);
}
