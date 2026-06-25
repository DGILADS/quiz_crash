import 'package:flutter/material.dart' show
    BuildContext, Material, MaterialType, SizedBox, StatelessWidget, Widget;
import 'package:flame/game.dart' show GameWidget;

import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;
import 'package:quiz_crash/presentation/overlays/feedback_overlay.dart'
    show FeedbackOverlay;
import 'package:quiz_crash/presentation/overlays/floating_text_overlay.dart'
    show FloatingTextOverlay;
import 'package:quiz_crash/presentation/overlays/hud_overlay.dart'
    show HudOverlay;
import 'package:quiz_crash/presentation/overlays/instructions_overlay.dart'
    show InstructionsOverlay;
import 'package:quiz_crash/presentation/overlays/loading_overlay.dart'
    show LoadingOverlay;
import 'package:quiz_crash/presentation/overlays/pause_overlay.dart'
    show PauseOverlay;
import 'package:quiz_crash/presentation/overlays/phase_up_banner.dart'
    show PhaseUpBanner;
import 'package:quiz_crash/presentation/overlays/question_overlay.dart'
    show QuestionOverlay;
import 'package:quiz_crash/presentation/overlays/resume_countdown_overlay.dart'
    show ResumeCountdownOverlay;
import 'package:quiz_crash/presentation/overlays/screen_flash_overlay.dart'
    show ScreenFlashOverlay;
import 'package:quiz_crash/presentation/overlays/error_overlay.dart'
    show ErrorOverlay;
import 'package:quiz_crash/presentation/screens/game_over_screen.dart'
    show GameOverScreen;
import 'package:quiz_crash/presentation/screens/win_screen.dart'
    show WinScreen;
import 'package:quiz_crash/presentation/screens/login_screen.dart'
    show LoginScreen;
import 'package:quiz_crash/presentation/screens/menu_screen.dart'
    show MenuScreen;
import 'package:quiz_crash/presentation/overlays/study_overlay.dart'
    show StudyOverlay;
import 'package:quiz_crash/presentation/screens/profile_screen.dart'
    show ProfileScreen;

/// Tela principal que hospeda o jogo Flame e seus overlays.
///
/// Encapsula um [GameWidget] do Flame e registra todos os overlay builders
/// que mapeiam overlays (HUD, perguntas, feedback, pausa, menu, game over,
/// erro) aos respectivos nomes definidos em [QuizCrashGame].
///
/// Extraída de [QuizCrashApp] para permitir uso independente da tela de jogo.
/// Corresponde ao estado de jogo ativo — é onde toda a gameplay acontece.
class GameScreen extends StatelessWidget {
  final QuizCrashGame game;

  const GameScreen({super.key, required this.game});

  /// Constrói o [GameWidget] do Flame com todos os overlay builders mapeados.
  ///
  /// Cada overlay builder recebe o contexto Flutter e a instância do jogo,
  /// retornando o widget correspondente ao estado atual da partida.
  @override
  Widget build(BuildContext context) {
    return GameWidget<QuizCrashGame>(
      game: game,
      // Mapa de overlays: cada chave corresponde a um overlay definido em QuizCrashGame.
      // O Flame ativa/desativa overlays conforme o estado do jogo muda.
      overlayBuilderMap: <String, Widget Function(BuildContext, QuizCrashGame)>{
        // HUD: barra superior com score, timer e streak (visível durante PlayingState).
        QuizCrashGame.overlayHud: (ctx, g) {
          final player = g.currentPlayer;
          // Multiplicador efetivo = streak × fase, calculado pelos serviços
          // reais para que o HUD reflita exatamente a pontuação aplicada.
          final gctx = g.context;
          double multiplier = 1.0;
          if (gctx != null) {
            final streakMult = gctx.scoreService.calculateMultiplier(
              player.streak,
              gctx.config.score.maxStreak,
              gctx.config.score.maxMultiplier,
            );
            final phaseIndex =
                player.phase.clamp(0, gctx.config.phases.length - 1);
            multiplier =
                streakMult * gctx.config.phases[phaseIndex].scoreMultiplier;
          }
          return Material(
            type: MaterialType.transparency,
            child: HudOverlay(
              player: player,
              phaseErrors: g.currentPhaseErrors,
              multiplier: multiplier,
              onPause: () => game.inputHandler.onTapPause(),
              isMuted: gctx?.audioService.isMuted ?? false,
              onToggleMute: () => gctx?.audioService.toggleMuted(),
              powerups: gctx?.powerupService,
              onActivatePowerup: (type) {
                if (gctx?.powerupService.activate(type) ?? false) {
                  gctx?.audioService.playPowerUp();
                }
              },
            ),
          );
        },
        // Pergunta: painel com enunciado e alternativas (visível durante PlayingState).
        QuizCrashGame.overlayQuestion: (ctx, g) {
          final question = g.currentQuestion;
          // Se não houver pergunta atual, retorna widget vazio (ocorre durante transições).
          if (question == null) return const SizedBox.shrink();
          return Material(
            type: MaterialType.transparency,
            child: QuestionOverlay(
              question: question,
              onAnswer: g.inputHandler.onTapAnswer,
            ),
          );
        },
        // Feedback: animação de acerto/erro exibida brevemente após cada resposta.
        QuizCrashGame.overlayFeedback: (ctx, g) => Material(
              type: MaterialType.transparency,
              child: FeedbackOverlay(
                isCorrect: g.lastWasCorrect ?? false,
                onComplete: () {/* tempo controlado por PlayingState */},
              ),
            ),
        // Pausa: overlay de pausa com botão de debounce de 500ms.
        QuizCrashGame.overlayPause: (ctx, g) => PauseOverlay(game: g),
        // Menu: tela inicial (sobrescreve o jogo quando ativo).
        QuizCrashGame.overlayMenu: (ctx, g) => MenuScreen(game: g),
        // Game Over: tela de fim de jogo com score e revisão.
        QuizCrashGame.overlayGameOver: (ctx, g) => GameOverScreen(game: g),
        // Win: tela de vitória ao completar todas as fases.
        QuizCrashGame.overlayWin: (ctx, g) => WinScreen(game: g),
        // Erro: tela de fallback quando os dados não podem ser carregados.
        QuizCrashGame.overlayError: (ctx, g) => ErrorOverlay(game: g),
        // Loading: indicador de progresso exibido durante o LoadingState.
        QuizCrashGame.overlayLoading: (ctx, g) => LoadingOverlay(game: g),
        // Instructions: tutorial de como jogar.
        QuizCrashGame.overlayInstructions: (ctx, g) =>
            InstructionsOverlay(game: g),
        // Phase-up banner: "FASE N" com elasticOut (F3.A).
        QuizCrashGame.overlayPhaseUp: (ctx, g) => PhaseUpBanner(
              game: g,
              phase: g.currentPlayer.phase + 1,
            ),
        // Resume countdown: "3, 2, 1, GO!" exibido ao retomar da pausa (F3.B4).
        QuizCrashGame.overlayResumeCountdown: (ctx, g) =>
            ResumeCountdownOverlay(game: g),
        // Floating text: feedback rápido (ex: "−5s" em resposta errada).
        // Lê texto/cor/Y do estado pendente de QuizCrashGame.
        'floatingText': (ctx, g) => FloatingTextOverlay(game: g),
        // Screen flash: clarão verde/vermelho de impacto em acerto/erro.
        QuizCrashGame.overlayScreenFlash: (ctx, g) => ScreenFlashOverlay(game: g),
        // Login/Auth: tela de autenticação (sign in, sign up, recovery).
        // Envolto em Material porque o overlay do Flame cria um lookup
        // boundary separado — TextFormField (TextField) exige um Material
        // ancestral dentro do mesmo boundary.
        QuizCrashGame.overlayLogin: (ctx, g) => Material(
              type: MaterialType.transparency,
              child: LoginScreen(game: g),
            ),
        // Perfil: estatísticas do jogador, histórico e ações de conta.
        QuizCrashGame.overlayProfile: (ctx, g) => ProfileScreen(game: g),
        QuizCrashGame.overlayStudy: (ctx, g) => StudyOverlay(game: g),
      },
    );
  }
}
