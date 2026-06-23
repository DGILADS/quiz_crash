import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/entities/game_result.dart'
    show GameResult, PlayerStats;
import 'package:quiz_crash/domain/entities/player_profile.dart'
    show PlayerProfile;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Tela de perfil do jogador — estatísticas, histórico e ações de conta.
///
/// Exibida como overlay fullscreen registrado em [GameScreen] sob a
/// chave `'profile'`. Acessa [GameContext.gameResultRepository] e
/// [GameContext.authService] para carregar dados persistidos.
///
/// Layout:
///   - Backdrop dark a 0.85 de opacidade (mantém o jogo visível por trás).
///   - Conteúdo rolável (Column + SingleChildScrollView) com seções:
///       1. Cabeçalho "PERFIL"
///       2. Identidade (nome + email ou "Modo Local")
///       3. Stats de destaque (3 cards: Best Score, Total Games, Accuracy)
///       4. Chips de detalhes (best phase, average score, correct/wrong, time)
///       5. Histórico "Últimas Partidas" (até 10 partidas)
///       6. Ações de autenticação
///       7. Botão "Fechar"
///   - Animação de fade-in na entrada (350ms, MotionConstants.appearCurve).
class ProfileScreen extends StatefulWidget {
  /// Referência ao jogo — usada para acessar [GameContext] (auth + results)
  /// e para mostrar/esconder o overlay.
  final QuizCrashGame game;

  const ProfileScreen({super.key, required this.game});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  /// Controlador de animação de entrada (fade-in).
  late final AnimationController _entrance;
  late final Animation<double> _fadeAnimation;

  /// Snapshot dos dados carregados. Null até a conclusão do [_loadData].
  _ProfileData? _data;

  /// Mensagem de erro caso o carregamento falhe. Null quando bem-sucedido.
  String? _loadError;

  /// Flag de carregamento — true enquanto [_loadData] está em andamento.
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entrance, curve: MotionConstants.appearCurve),
    );
    _entrance.forward();

    // Carrega dados de forma assíncrona após o primeiro frame para evitar
    // chamar setState durante o build inicial.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  /// Carrega [PlayerStats] e histórico de partidas do repositório.
  ///
  /// Resolve o [playerId] a partir de [IAuthService.currentUser] — jogadores
  /// offline (sem conta) recebem um id local estável gerado pelo profile
  /// carregado via [IGameResultRepository.loadProfile].
  Future<void> _loadData() async {
    final ctx = widget.game.context;
    if (ctx == null) {
      setState(() {
        _isLoading = false;
        _loadError = 'Contexto do jogo não inicializado.';
      });
      return;
    }

    final auth = ctx.authService;
    final repo = ctx.gameResultRepository;

    try {
      // Resolve o id do jogador: autenticado usa o profile do auth;
      // offline tenta carregar o profile local; fallback para 'local'.
      String playerId = auth.currentUser?.id ?? 'local';
      if (auth.currentUser == null) {
        final cached = await repo.loadProfile(playerId);
        if (cached != null) playerId = cached.id;
      }

      final stats = await repo.getStats(playerId);
      final history = await repo.getHistory(playerId, limit: 10);
      if (!mounted) return;
      setState(() {
        _data = _ProfileData(
          user: auth.currentUser,
          stats: stats,
          history: history,
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Não foi possível carregar o perfil.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Material(
        type: MaterialType.transparency,
        color: Colors.transparent,
        child: Container(
          color: AppColors.surfaceWithOpacity(0.85),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              // Limite de leitura em telas largas (tablets / desktop).
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                padding: AppSpacing.screenPadding,
                child: _buildBody(),
              ),
            ),
          ),
          ),
        ),
      ),
    );
  }

  /// Constrói o corpo: carregamento, erro ou conteúdo completo.
  Widget _buildBody() {
    if (_isLoading) {
      return const _LoadingView();
    }
    if (_loadError != null) {
      return _ErrorView(
        message: _loadError!,
        onRetry: () {
          setState(() {
            _isLoading = true;
            _loadError = null;
          });
          _loadData();
        },
        onClose: () => widget.game.hideOverlay('profile'),
      );
    }
    final data = _data!;
    return _buildContent(data);
  }

  /// Compõe as seções do perfil a partir dos dados carregados.
  Widget _buildContent(_ProfileData data) {
    final auth = widget.game.context!.authService;
    final isAuthenticated = auth.isAuthenticated;
    final user = data.user;
    final stats = data.stats;
    final accuracy = stats.accuracy;
    final accuracyColor = _accuracyColor(accuracy);
    final hasHistory = data.history.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // === Header ===
        const _Header(),
        const SizedBox(height: AppSpacing.xl),

        // === Section 1 — Player info ===
        _Section(
          title: 'Identidade',
          child: _IdentityCard(
            user: user,
            isAuthenticated: isAuthenticated,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // === Section 2 — Stats cards ===
        _Section(
          title: 'Estatísticas',
          child: Row(
            children: [
              Expanded(
                child: _BigStatCard(
                  label: 'Melhor',
                  value: '${stats.bestScore}',
                  color: AppColors.gold,
                  valueSize: 40,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _BigStatCard(
                  label: 'Partidas',
                  value: '${stats.totalGames}',
                  color: AppColors.accent,
                  valueSize: 32,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _BigStatCard(
                  label: 'Precisão',
                  value: '${accuracy.toStringAsFixed(0)}%',
                  color: accuracyColor,
                  valueSize: 32,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // === Section 3 — Detail chips ===
        _Section(
          title: 'Detalhes',
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _DetailChip(
                label: 'Melhor Fase',
                value: '${stats.bestPhase}',
              ),
              _DetailChip(
                label: 'Score Médio',
                value: stats.averageScore.toStringAsFixed(0),
              ),
              _DetailChip(
                label: 'Acertos',
                value: '${stats.totalCorrect}',
                valueColor: AppColors.correct,
              ),
              _DetailChip(
                label: 'Erros',
                value: '${stats.totalWrong}',
                valueColor: AppColors.wrong,
              ),
              _DetailChip(
                label: 'Tempo Total',
                value: _formatDuration(stats.totalTimeSeconds),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // === Section 4 — Recent games ===
        _Section(
          title: 'Últimas Partidas',
          child: hasHistory
              ? _HistoryList(history: data.history)
              : const _EmptyHistory(),
        ),
        const SizedBox(height: AppSpacing.lg),

        // === Section 5 — Auth actions ===
        _Section(
          title: 'Conta',
          child: isAuthenticated
              ? _DangerActionButton(
                  label: 'Sair da conta',
                  onPressed: _handleSignOut,
                )
              : _PrimaryActionButton(
                  label: 'Entrar / Criar Conta',
                  onPressed: _handleSignIn,
                ),
        ),
        const SizedBox(height: AppSpacing.xl),

        // === Footer ===
        ElevatedButton(
          onPressed: () => widget.game.hideOverlay('profile'),
          style: AppButtonStyles.secondary,
          child: const Text('Fechar'),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  /// Encerrar sessão do Supabase (não falha a UI se já estava deslogado).
  Future<void> _handleSignOut() async {
    final ctx = widget.game.context;
    if (ctx == null) return;
    try {
      await ctx.authService.signOut();
    } catch (_) {
      // Silencioso: o overlay será fechado independente de erro de rede.
    }
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _data = null;
    });
    widget.game.hideOverlay('profile');
  }

  /// Exibe o overlay de login/cadastro. Se a chave 'login' ainda não
  /// estiver registrada, o hide é uma operação segura no-op visual.
  void _handleSignIn() {
    widget.game.showOverlay('login');
  }
}

// ---------------------------------------------------------------------------
// Data snapshot
// ---------------------------------------------------------------------------

/// Snapshot imutável dos dados carregados pelo [_ProfileScreenState].
class _ProfileData {
  final PlayerProfile? user;
  final PlayerStats stats;
  final List<GameResult> history;

  const _ProfileData({
    required this.user,
    required this.stats,
    required this.history,
  });
}

// ---------------------------------------------------------------------------
// Helpers (funções puras)
// ---------------------------------------------------------------------------

/// Mapeia precisão (%) para a cor do card/texto:
/// verde ≥70%, âmbar ≥40%, vermelho caso contrário.
Color _accuracyColor(double accuracy) {
  if (accuracy >= 70) return AppColors.correct;
  if (accuracy >= 40) return AppColors.timerWarning;
  return AppColors.wrong;
}

/// Formata segundos como "Xh Ym" (ex: 3725s → "1h 2m").
String _formatDuration(int totalSeconds) {
  if (totalSeconds <= 0) return '0m';
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  if (hours == 0) return '${minutes}m';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}

/// Formata data para exibição curta (ex: "12/06 14:30").
String _formatPlayedAt(DateTime when) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(when.day)}/${two(when.month)} ${two(when.hour)}:${two(when.minute)}';
}

// ---------------------------------------------------------------------------
// Section primitives
// ---------------------------------------------------------------------------

/// Cabeçalho "PERFIL" centralizado em Orbitron bold 32px.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'PERFIL',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: 'Orbitron',
        color: AppColors.textPrimary,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        letterSpacing: 4,
      ),
    );
  }
}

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

// ---------------------------------------------------------------------------
// Section 1 — Identity card
// ---------------------------------------------------------------------------

/// Card mostrando nome do jogador + email ou tag "Modo Local".
class _IdentityCard extends StatelessWidget {
  final PlayerProfile? user;
  final bool isAuthenticated;

  const _IdentityCard({
    required this.user,
    required this.isAuthenticated,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = user?.name ?? 'Jogador';
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: AppSpacing.cardPadding,
      child: Row(
        children: [
          // Avatar circular com a inicial do nome (estilo sci-fi).
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.18),
              border: Border.all(color: AppColors.primary, width: 1.5),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              displayName.isNotEmpty
                  ? displayName.characters.first.toUpperCase()
                  : 'J',
              style: const TextStyle(
                fontFamily: 'Orbitron',
                color: AppColors.primary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isAuthenticated
                      ? (user?.email ?? '')
                      : '(Modo Local)',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 2 — Big stat cards
// ---------------------------------------------------------------------------

/// Card de estatística grande: número Orbitron (color) + rótulo em Inter.
class _BigStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final double valueSize;

  const _BigStatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.valueSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: color,
              fontSize: valueSize,
              fontWeight: FontWeight.bold,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: color.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 3 — Detail chips
// ---------------------------------------------------------------------------

/// Chip pequeno para estatísticas secundárias (label em Inter, valor Orbitron).
class _DetailChip extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailChip({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = valueColor ?? AppColors.textPrimary;
    return Container(
      padding: AppSpacing.badgePadding,
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceLight, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontFamily: 'Inter',
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 4 — History
// ---------------------------------------------------------------------------

/// Lista de cards de histórico (últimas partidas).
class _HistoryList extends StatelessWidget {
  final List<GameResult> history;

  const _HistoryList({required this.history});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < history.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _HistoryCard(result: history[i]),
        ],
      ],
    );
  }
}

/// Card de uma partida do histórico: data, fase, score e precisão.
class _HistoryCard extends StatelessWidget {
  final GameResult result;

  const _HistoryCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final accuracy = result.accuracy;
    final accuracyColor = _accuracyColor(accuracy);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: AppSpacing.cardPadding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Coluna esquerda: data + fase.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatPlayedAt(result.playedAt),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Fase ${result.phaseReached}',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Coluna direita: score + precisão.
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${result.score}',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  color: AppColors.gold,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${accuracy.toStringAsFixed(0)}%  '
                '${result.correctAnswers}✓ ${result.wrongAnswers}✗',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: accuracyColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Placeholder exibido quando o jogador ainda não tem partidas registradas.
class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceLight, width: 1),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: const Text(
        'Nenhuma partida registrada ainda.\nJogue uma partida para começar!',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Inter',
          color: AppColors.textMuted,
          fontSize: 14,
          height: 1.4,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section 5 — Auth action buttons
// ---------------------------------------------------------------------------

/// Botão primário fullwidth usado para "Entrar / Criar Conta".
class _PrimaryActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _PrimaryActionButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: AppButtonStyles.primary,
        child: Text(label),
      ),
    );
  }
}

/// Botão danger fullwidth usado para "Sair da conta".
class _DangerActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _DangerActionButton({
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: AppButtonStyles.danger,
        child: Text(label),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Loading + error states
// ---------------------------------------------------------------------------

/// Indicador de carregamento centralizado.
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.huge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor:
                  AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            'Carregando perfil...',
            style: TextStyle(
              fontFamily: 'Inter',
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado de erro com mensagem e botões de ação (tentar novamente / fechar).
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.huge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            color: AppColors.danger,
            size: 56,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton(
            onPressed: onRetry,
            style: AppButtonStyles.primary,
            child: const Text('Tentar Novamente'),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton(
            onPressed: onClose,
            style: AppButtonStyles.secondary,
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}
