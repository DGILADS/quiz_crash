import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de instruções — "COMO JOGAR".
///
/// Exibe um guia completo com perfil do jogador, objetivo, progressão das
/// 5 fases, sistema de dificuldade, condições de derrota e vitória.
///
/// Layout:
///   - Backdrop fullscreen com surface a 0.85 de opacidade.
///   - Content rolável centralizado com maxWidth 600.
///   - Seções separadas com títulos em Inter e cards em surfaceDeep.
///   - Fade-in na entrada (300ms).
class InstructionsOverlay extends StatefulWidget {
  /// Referência ao jogo para acessar [QuizCrashGame.hideOverlay].
  final QuizCrashGame game;

  const InstructionsOverlay({super.key, required this.game});

  @override
  State<InstructionsOverlay> createState() => _InstructionsOverlayState();
}

class _InstructionsOverlayState extends State<InstructionsOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.pauseFadeMs),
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
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Material(
        type: MaterialType.transparency,
        color: Colors.transparent,
        child: Container(
          // Backdrop fullscreen — mantém o jogo visível por trás de forma sutil.
          color: AppColors.surfaceWithOpacity(0.85),
          child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: ConstrainedBox(
                // Limite de leitura em telas largas (tablets / desktop).
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: AppSpacing.xl),
                    _buildProfileSection(),
                    const SizedBox(height: AppSpacing.xl),
                    _buildObjectiveSection(),
                    const SizedBox(height: AppSpacing.xl),
                    _buildPhasesSection(),
                    const SizedBox(height: AppSpacing.xl),
                    _buildDifficultySection(),
                    const SizedBox(height: AppSpacing.xl),
                    _buildLossSection(),
                    const SizedBox(height: AppSpacing.xl),
                    _buildWinSection(),
                    const SizedBox(height: AppSpacing.xl * 2),
                    _buildBackButton(),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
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
    return const Column(
      children: [
        Text(
          'COMO JOGAR',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: AppColors.textPrimary,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          'Prepare-se para construir um mundo através do conhecimento!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // Section: Perfil do Jogador
  // ===========================================================================

  Widget _buildProfileSection() {
    return _Section(
      title: 'PERFIL DO JOGADOR',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Antes de começar sua aventura, você pode acessar a área Perfil para:',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _bulletRow('Criar sua conta.'),
            _bulletRow('Fazer login.'),
            _bulletRow('Fazer logout.'),
            _bulletRow('Salvar seu progresso.'),
            _bulletRow('Acompanhar suas estatísticas e evolução.'),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Ao jogar conectado à sua conta, seus dados ficam armazenados e poderão '
              'ser recuperados em futuras partidas, permitindo acompanhar seu '
              'desempenho ao longo do tempo.',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Section: Objetivo do Jogo
  // ===========================================================================

  Widget _buildObjectiveSection() {
    return _Section(
      title: 'OBJETIVO DO JOGO',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O Quiz Crash é um jogo de perguntas e respostas em que você deve '
              'evoluir através de cinco fases do universo e da formação de um planeta.',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Para avançar, você precisa responder corretamente às perguntas '
              'antes que o tempo termine.',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Cada fase representa uma etapa da evolução cósmica e possui um '
              'nível de dificuldade próprio.',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Section: Progressão das Fases
  // ===========================================================================

  Widget _buildPhasesSection() {
    return _Section(
      title: 'PROGRESSÃO DAS FASES',
      child: Column(
        children: [
          _PhaseCard(
            number: 1,
            name: 'Estrela',
            difficulty: 'Fácil',
            difficultyColor: AppColors.primary,
            description: 'Esta é a fase inicial da jornada.',
            correctNeeded: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          _PhaseCard(
            number: 2,
            name: 'Galáxia',
            difficulty: 'Fácil',
            difficultyColor: AppColors.primary,
            description: 'A energia começa a se organizar e formar uma galáxia.',
            correctNeeded: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          _PhaseCard(
            number: 3,
            name: 'Terra Seca',
            difficulty: 'Média',
            difficultyColor: AppColors.timerWarning,
            description: 'Um planeta começa a tomar forma, ainda sem oceanos.',
            correctNeeded: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          _PhaseCard(
            number: 4,
            name: 'Terra com Água e Ilhas',
            difficulty: 'Média',
            difficultyColor: AppColors.timerWarning,
            description: 'Oceanos e continentes começam a surgir.',
            correctNeeded: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          _PhaseCard(
            number: 5,
            name: 'Terra Completa',
            difficulty: 'Difícil',
            difficultyColor: AppColors.danger,
            description: 'A Terra está totalmente formada.',
            correctNeeded: 3,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Section: Sistema de Dificuldade
  // ===========================================================================

  Widget _buildDifficultySection() {
    return _Section(
      title: 'SISTEMA DE DIFICULDADE',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O jogo possui três níveis de dificuldade:',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _difficultyRow('Fácil:', 'Fase 1 e Fase 2', AppColors.primary),
            const SizedBox(height: AppSpacing.sm),
            _difficultyRow(
                'Médio:', 'Fase 3 e Fase 4', AppColors.timerWarning),
            const SizedBox(height: AppSpacing.sm),
            _difficultyRow('Difícil:', 'Fase 5', AppColors.danger),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'À medida que você avança:',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _bulletRow('O tempo disponível para responder diminui.'),
            _bulletRow('O desafio aumenta gradualmente.'),
            _bulletRow(
                'Sua capacidade de raciocínio rápido será colocada à prova.'),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Section: Como Perder
  // ===========================================================================

  Widget _buildLossSection() {
    return _Section(
      title: 'COMO PERDER',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O jogo será encerrado se:',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _bulletRow('O tempo para responder acabar.'),
            _bulletRow(
                'Você acumular erros suficientes para esgotar suas chances.'),
            _bulletRow('Seu planeta for destruído pelos impactos.'),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Quando isso acontecer, a partida termina e será necessário '
              'iniciar uma nova tentativa.',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Section: Como Vencer
  // ===========================================================================

  Widget _buildWinSection() {
    return _Section(
      title: 'COMO VENCER',
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceDeep,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Para vencer, você deverá:',
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _bulletRow('Completar todas as 5 fases.'),
            _bulletRow('Acertar 3 perguntas em cada fase.'),
            _bulletRow(
                'Sobreviver aos desafios até formar completamente a Terra.'),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: AppSpacing.cardPadding,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    'Total necessário para concluir a jornada:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    '15 RESPOSTAS CORRETAS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      color: AppColors.gold,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Boa sorte e prepare-se para construir um mundo através do conhecimento!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // Botão Voltar
  // ===========================================================================

  Widget _buildBackButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () =>
            widget.game.hideOverlay(QuizCrashGame.overlayInstructions),
        style: AppButtonStyles.primary,
        child: const Text('VOLTAR'),
      ),
    );
  }

  // ===========================================================================
  // Helpers
  // ===========================================================================

  /// Linha com bullet point estilizado.
  Widget _bulletRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '•',
            style: TextStyle(
              fontFamily: 'Inter',
              color: AppColors.gold,
              fontSize: 16,
              height: 1.5,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Linha de dificuldade com cor associada.
  Widget _difficultyRow(String label, String phases, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          phases,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// Section widget
// ===========================================================================

/// Wrapper de seção: título discreto em Inter + child com conteúdo.
class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

// ===========================================================================
// Phase card
// ===========================================================================

/// Card de uma fase: número, nome, badge de dificuldade, descrição e meta.
class _PhaseCard extends StatelessWidget {
  final int number;
  final String name;
  final String difficulty;
  final Color difficultyColor;
  final String description;
  final int correctNeeded;

  const _PhaseCard({
    required this.number,
    required this.name,
    required this.difficulty,
    required this.difficultyColor,
    required this.description,
    required this.correctNeeded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.surfaceLight,
          width: 1,
        ),
      ),
      padding: AppSpacing.cardPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Número da fase em destaque
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                fontFamily: 'Orbitron',
                color: AppColors.gold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          // Conteúdo
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nome + difficulty badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: AppSpacing.badgePadding,
                      decoration: BoxDecoration(
                        color: difficultyColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: difficultyColor.withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        difficulty,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: difficultyColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                // Descrição
                Text(
                  description,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                // Meta: acertos necessários
                Text(
                  'Acerte $correctNeeded perguntas para avançar.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.primary.withValues(alpha: 0.85),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
