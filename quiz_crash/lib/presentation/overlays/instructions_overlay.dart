import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de instruções — "COMO JOGAR".
///
/// Exibe um cartão centralizado com 3 passos curtos explicando a
/// mecânica do jogo (responder perguntas, ganhar pontos com streaks,
/// sobreviver 5 fases). Apresentado a partir do menu principal via
/// [QuizCrashGame.overlayInstructions] e removido pelo botão "VOLTAR".
///
/// Layout:
///   - Backdrop fullscreen com surface a 0.85 de opacidade.
///   - Card central, fundo surfaceDeep, padding lg, maxWidth 600.
///   - 3 linhas numeradas (número Orbitron gold + texto Inter).
///   - Botão "VOLTAR" primário abaixo das instruções.
class InstructionsOverlay extends StatelessWidget {
  /// Referência ao jogo para acessar [QuizCrashGame.showOverlay] /
  /// [QuizCrashGame.hideOverlay].
  final QuizCrashGame game;

  const InstructionsOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Backdrop fullscreen — mantém o jogo visível por trás de forma sutil.
      color: AppColors.surfaceWithOpacity(0.85),
      child: Center(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: ConstrainedBox(
            // Limite de leitura em telas largas (tablets / desktop).
            constraints: const BoxConstraints(maxWidth: 600),
            child: Container(
              color: AppColors.surfaceDeep,
              padding: AppSpacing.cardPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _instructionRow(
                    number: '1',
                    text:
                        'Responda perguntas de ciência para destruir meteoros.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _instructionRow(
                    number: '2',
                    text:
                        'Cada acerto te dá pontos. Sequências de acertos (streak) multiplicam sua pontuação.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _instructionRow(
                    number: '3',
                    text:
                        'Sobreviva o maior tempo possível. 5 fases, dificuldade crescente.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: ElevatedButton(
                      onPressed: () => game.hideOverlay(
                        QuizCrashGame.overlayInstructions,
                      ),
                      style: AppButtonStyles.primary,
                      child: const Text('VOLTAR'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Linha numerada: número em destaque (Orbitron gold) + texto (Inter).
  Widget _instructionRow({
    required String number,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: const TextStyle(
            fontFamily: 'Orbitron',
            color: AppColors.gold,
            fontSize: 36,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }
}
