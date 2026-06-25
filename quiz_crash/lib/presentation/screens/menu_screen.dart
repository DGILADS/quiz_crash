import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Tela inicial do jogo — menu principal em tela cheia.
///
/// Exibe o título "IMPACT QUIZ" com gradiente via [ShaderMask],
/// animação de fade-in, subtítulo descritivo, botão "JOGAR" que emite
/// [GameEvent.start] para iniciar a partida, botões "COMO JOGAR",
/// "PERFIL", "ESTUDOS" e texto de versão fixado no rodapé.
///
/// Aplicam um efeito de hover via [MouseRegion] + [AnimatedScale] para
/// feedback visual em Web/desktop — no mobile o toque convencional continua
/// funcionando sem hover.
///
/// Corresponde ao estado inicial do jogo (antes do jogo começar).
/// Usada como overlay [QuizCrashGame.overlayMenu] no [GameScreen].
class MenuScreen extends StatefulWidget {
  final QuizCrashGame game;

  const MenuScreen({super.key, required this.game});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  /// Inicializa o controlador de animação e dispara o fade-in do título.
  @override
  void initState() {
    super.initState();
    // Animação de fade-in para o título — 800ms com curva easeOut.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.menuFadeMs),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: MotionConstants.appearCurve),
    );
    _controller.forward();
  }

  /// Libera o controlador de animação ao remover a tela.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Toca o som de clique e executa a ação do botão.
  void _click(VoidCallback action) {
    widget.game.context?.audioService.playButtonClick();
    action();
  }

  /// Selo compacto de progressão na home: nível atual + missão diária.
  /// Gancho de retenção visível antes mesmo de jogar. Oculto se o contexto
  /// ainda não foi carregado (não deveria ocorrer no MenuState).
  Widget _buildMetaBadge() {
    final meta = widget.game.context?.metaProgressService;
    if (meta == null) return const SizedBox.shrink();

    final level = meta.currentLevel();
    final mission = meta.currentMission();
    final missionText = mission.isComplete
        ? 'Missão diária concluída ✓'
        : 'Missão: ${mission.progress}/${mission.target} acertos hoje';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
          ),
          child: Text(
            'NÍVEL ${level.level}  ·  ${level.totalXp} XP',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: AppColors.gold,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          missionText,
          style: TextStyle(
            color: mission.isComplete
                ? AppColors.correct
                : AppColors.textMuted,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  /// Constrói o layout do menu: fundo semi-transparente, título gradiente
  /// animado, subtítulo, botões com hover responsivo e versão no rodapé.
  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppColors.surfaceDeep,
        child: Column(
        children: [
          const Spacer(flex: 1),
          // Título com gradiente via ShaderMask e fade-in.
          FadeTransition(
            opacity: _fadeAnimation,
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  AppColors.gold,
                  Colors.white,
                  AppColors.accent,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ).createShader(bounds),
              child: const Text(
                'IMPACT\nQUIZ',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Subtítulo descritivo.
          const Text(
            'Teste seus conhecimentos!',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          _buildMetaBadge(),
          const Spacer(flex: 1),
          // Botão "JOGAR" — inicia a partida.
          _AnimatedMenuButton(
            label: 'JOGAR',
            onPressed: () =>
                _click(() => widget.game.eventBus.emit(GameEvent.start)),
            style: AppButtonStyles.large,
          ),
          const SizedBox(height: AppSpacing.md),
          // Botão "COMO JOGAR" — abre o overlay de instruções.
          _AnimatedMenuButton(
            label: 'COMO JOGAR',
            onPressed: () => _click(() => widget.game
                .showOverlay(QuizCrashGame.overlayInstructions)),
            style: AppButtonStyles.secondary,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Botão "PERFIL" — abre o overlay de perfil.
          _AnimatedMenuButton(
            label: 'PERFIL',
            onPressed: () => _click(() => widget.game
                .showOverlay(QuizCrashGame.overlayProfile)),
            style: AppButtonStyles.secondary,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Botão "ESTUDOS" — abre o overlay com perguntas e respostas.
          _AnimatedMenuButton(
            label: 'ESTUDOS',
            onPressed: () => _click(() => widget.game
                .showOverlay(QuizCrashGame.overlayStudy)),
            style: AppButtonStyles.secondary,
          ),
          const Spacer(flex: 1),
          // Texto de versão fixado no rodapé (cor discreta para não distrair).
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.xl),
            child: Text(
              'versão 1.0.0',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

/// Botão do menu com efeito de hover responsivo.
///
/// Usa [MouseRegion] para detectar entrada/saída do cursor (Web/desktop)
/// e [AnimatedScale] para suavizar a transição de escala 1.0 → 1.05.
/// Em dispositivos touch o hover nunca dispara — o botão funciona com
/// o toque normal sem efeito visual extra.
class _AnimatedMenuButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final ButtonStyle style;

  const _AnimatedMenuButton({
    required this.label,
    required this.onPressed,
    required this.style,
  });

  @override
  State<_AnimatedMenuButton> createState() => _AnimatedMenuButtonState();
}

class _AnimatedMenuButtonState extends State<_AnimatedMenuButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: ElevatedButton(
          onPressed: widget.onPressed,
          style: widget.style,
          child: Text(widget.label),
        ),
      ),
    );
  }
}
