import 'package:flutter/cupertino.dart';

import 'package:quiz_crash/core/game_context_factory.dart';
import 'package:quiz_crash/domain/enums/game_event.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart';
import 'package:quiz_crash/presentation/states/i_game_state.dart';

/// Estado inicial que inicializa o contexto do jogo (perguntas, config, serviços).
///
/// Ativo apenas durante o bootstrap. Não possui overlay — o jogador vê a
/// tela de splash gerenciada pelo Flame.
///
/// Consome: —
/// Emite: [GameEvent.loaded] (sucesso) ou [GameEvent.error] (falha).
/// Transições: Loading → Menu (loaded), Loading → Error (error).
///
/// O carregamento é disparado de forma fire-and-forget no [enter]: o Future
/// do [GameContextFactory.create] roda em segundo plano e, ao resolver,
/// injeta o resultado no barramento de eventos. A máquina de estados
/// consome o evento no próximo ciclo de [update].
///
/// Causas comuns de erro:
///   - JSON de perguntas vazio (ex: questions_en.json sem entradas).
///   - Falha ao carregar asset via rootBundle.
///   - Config de fase inválida no game_config.json.
///
/// Rota de retry: Error → (loaded) → Loading → (loaded) → Menu.
class LoadingState implements IGameState {
  final Locale _locale;

  LoadingState(this._locale);

  @override
  void enter(QuizCrashGame game) {
    // ignore: avoid_print
    print('LoadingState entered');

    // Dispara carregamento assíncrono — o Future NÃO é aguardado aqui.
    // O resultado flui de volta pelo barramento de eventos no próximo frame
    // em que o Future resolver.
    GameContextFactory.create(_locale).then((ctx) async {
      game.context = ctx;
      await ctx.audioService.preload();
      // Sucesso: notifica a máquina de estados para transitar → Menu.
      game.eventBus.emit(GameEvent.loaded);
    }).catchError((Object error) {
      // Armazena a mensagem para o ErrorState exibi-la no overlay.
      game.lastErrorMessage = error.toString();
      game.eventBus.emit(GameEvent.error);
    });
  }

  @override
  void exit(QuizCrashGame game) {
    // Nada a liberar — os recursos são mantidos no GameContext.
  }

  @override
  void update(double dt, QuizCrashGame game) {
    // O Future do carregamento gerencia a si próprio; sem trabalho por frame.
  }

  @override
  bool canTransitionTo(GameEvent event) {
    // Apenas os dois resultados possíveis do carregamento são aceitos.
    return event == GameEvent.loaded || event == GameEvent.error;
  }
}
