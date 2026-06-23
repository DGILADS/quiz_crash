import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/entities/question.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Study overlay — exibe todas as perguntas e respostas para consulta.
///
/// Layout:
///   - Backdrop fullscreen com surface a 0.85 de opacidade.
///   - Título "ESTUDOS" (Orbitron 32px bold gold) e subtítulo (Inter 14px).
///   - Lista rolável de cards com pergunta, resposta correta e explicação.
///   - Botão "VOLTAR" fixo ao rodapé.
///   - Fade-in na entrada (350ms, appearCurve).
class StudyOverlay extends StatefulWidget {
  final QuizCrashGame game;

  const StudyOverlay({super.key, required this.game});

  @override
  State<StudyOverlay> createState() => _StudyOverlayState();
}

class _StudyOverlayState extends State<StudyOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.questionAppearMs),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: MotionConstants.appearCurve),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.game.context!.questions;

    return Material(
      type: MaterialType.transparency,
      color: Colors.transparent,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          color: AppColors.surfaceWithOpacity(0.85),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.lg),
                _buildHeader(),
                const SizedBox(height: AppSpacing.sm),
                _buildSubtitle(),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      return _buildQuestionCard(index, questions[index]);
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildBackButton(),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // Header
  // ===========================================================================

  Widget _buildHeader() {
    return const Text(
      'ESTUDOS',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Orbitron',
        color: AppColors.gold,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        letterSpacing: 4,
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      'Todas as perguntas e respostas para você se preparar',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Inter',
        color: AppColors.textSecondary,
        fontSize: 14,
        height: 1.4,
      ),
    );
  }

  // ===========================================================================
  // Question card
  // ===========================================================================

  Widget _buildQuestionCard(int index, Question question) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceLight, width: 1),
      ),
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pergunta ${index + 1}',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: AppColors.gold,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            question.text,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: AppColors.textPrimary,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Resposta correta:',
            style: TextStyle(
              fontFamily: 'Inter',
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            question.answers[question.correctIndex],
            style: const TextStyle(
              fontFamily: 'Inter',
              color: AppColors.correct,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          if (question.explanation.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              question.explanation,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textMuted,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // Back button
  // ===========================================================================

  Widget _buildBackButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () =>
            widget.game.hideOverlay(QuizCrashGame.overlayStudy),
        style: AppButtonStyles.primary,
        child: const Text('VOLTAR'),
      ),
    );
  }
}
