import 'package:flutter/cupertino.dart';

import 'package:quiz_crash/core/game_context_factory.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Estado inicial que inicializa o contexto do jogo (perguntas, config, serviços).
///
/// Ativo apenas durante o bootstrap. Não possui overlay próprio — o overlay
/// de loading ([QuizCrashGame.overlayLoading]) é gerenciado por este estado
/// enquanto o [GameContextFactory.create] roda em segundo plano.
///
/// Consome: —
/// Emite: [GameEvent.loaded] (sucesso + [playAfterLoad] `false`),
///        [GameEvent.playReady] (sucesso + [playAfterLoad] `true`),
///        [GameEvent.error] (falha).
/// Transições: Loading → Menu (loaded), Loading → Playing (playReady),
///             Loading → Error (error).
///
/// O carregamento é disparado de forma fire-and-forget no [enter]: o Future
/// do [GameContextFactory.create] roda em segundo plano e, ao resolver,
/// injeta o resultado no barramento de eventos. A máquina de estados
/// consome o evento no próximo ciclo de [update].
///
/// [playAfterLoad] `true` faz o estado emitir [GameEvent.playReady] ao
/// concluir o carregamento, fazendo a máquina saltar o [MenuState] e ir
/// direto para [PlayingState]. Usado pelo fluxo "Jogar Novamente" no
/// game over para retomar a partida sem passar pelo menu.
///
/// Causas comuns de erro:
///   - JSON de perguntas vazio (ex: questions_en.json sem entradas).
///   - Falha ao carregar asset via rootBundle.
///   - Config de fase inválida no game_config.json.
///
/// Rota de retry: Error → (loaded) → Loading → (loaded) → Menu.
class LoadingState implements IGameState {
  final Locale _locale;

  /// Quando `true`, o estado emite [GameEvent.playReady] em vez de
  /// [GameEvent.loaded] ao concluir o carregamento — pulando o menu
  /// inicial e indo direto para [PlayingState].
  final bool playAfterLoad;

  LoadingState(this._locale, {this.playAfterLoad = false});

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('LoadingState entered (playAfterLoad=$playAfterLoad)');

    // Exibe o overlay de loading imediatamente — o jogador deve ver
    // feedback visual enquanto as perguntas são carregadas do bundle.
    game.showOverlay(QuizCrashGame.overlayLoading);

    // Dispara carregamento assíncrono — o Future NÃO é aguardado aqui.
    // O resultado flui de volta pelo barramento de eventos no próximo frame
    // em que o Future resolver.
    GameContextFactory.create(_locale).then((ctx) async {
      game.context = ctx;
      await ctx.audioService.preload();
      // Sucesso: notifica a máquina de estados para transitar.
      // Se playAfterLoad=true, emite playReady (vai direto para Playing);
      // caso contrário, emite loaded (vai para Menu, como antes).
      game.eventBus.emit(
        playAfterLoad ? GameEvent.playReady : GameEvent.loaded,
      );
    }).catchError((Object error) {
      // Armazena a mensagem para o ErrorState exibi-la no overlay.
      game.lastErrorMessage = error.toString();
      game.eventBus.emit(GameEvent.error);
    });
  }

  @override
  void exit(QuizCrashGame game) {
    // Esconde o overlay de loading ao sair — independente de o destino
    // ser Menu, Playing ou Error.
    game.hideOverlay(QuizCrashGame.overlayLoading);
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // O Future do carregamento gerencia a si próprio; sem trabalho por frame.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    // Apenas os três resultados possíveis do carregamento são aceitos.
    // playReady é emitido por este próprio estado e consumido por
    // QuizCrashGame._processEvent (que o trata como evento interno e
    // não passa por canTransitionTo).
    return event == GameEvent.loaded || event == GameEvent.error;
  }
}
