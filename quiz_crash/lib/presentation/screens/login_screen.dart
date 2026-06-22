import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/core/motion_constants.dart';
import 'package:quiz_crash/domain/contracts/i_auth_service.dart'
    show IAuthService;
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Tela de autenticação renderizada como overlay do jogo.
///
/// Acessada via `game.showOverlay(LoginScreen.overlayId)` a partir de
/// qualquer estado. Suporta três modos alternáveis pelo usuário:
///
///   - [signIn]: email + senha + entrar + link "esqueci a senha".
///   - [signUp]: nome + email + senha + criar conta.
///   - [recovery]: email + enviar link de recuperação.
///
/// Integra com [IAuthService] através de `game.context!.authService`.
/// Em signIn/signUp bem-sucedidos, fecha o overlay e exibe um SnackBar
/// de boas-vindas. Em recovery bem-sucedido, exibe mensagem inline
/// (`Verifique seu email`).
///
/// Identificador de overlay: [overlayId] (`'login'`). Para registrar
/// no `overlayBuilderMap` do `GameScreen`:
///
/// ```dart
/// LoginScreen.overlayId: (ctx, g) => LoginScreen(game: g),
/// ```
///
/// Layout:
///   - Backdrop fullscreen com `surface` a 0.85 de opacidade (mesmo
///     padrão dos outros overlays).
///   - Card central com `surfaceDeep`, borda sutil, `maxWidth: 460`,
///     cantos arredondados (16 px).
///   - Header: "QUIZ CRASH" (Orbitron gold, 36 px) + subtítulo.
///   - Toggle segmentado "ENTRAR" / "CRIAR CONTA" (esmaecido em
///     recovery, que exibe link "Voltar ao login" no lugar).
///   - Formulário com [TextFormField]s estilizados (fundo `surfaceDeep`,
///     borda cinza, foco em `primary`).
///   - Banner de erro (vermelho) e banner de sucesso (verde) inline.
///   - Footer: "JOGAR SEM CONTA" (estilo `secondary`) + "Voltar"
///     (estilo `outlined`).
///   - Animação de fade-in (300 ms) na entrada.
class LoginScreen extends StatefulWidget {
  /// Identificador usado por `game.showOverlay()` / `game.hideOverlay()`.
  static const String overlayId = 'login';

  /// Referência ao jogo para acessar [IAuthService] via
  /// `game.context!.authService` e para gerenciar overlays/eventos.
  final QuizCrashGame game;

  const LoginScreen({super.key, required this.game});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Modo de autenticação exibido pelo formulário.
enum _AuthMode { signIn, signUp, recovery }

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // Controladores de animação
  // ---------------------------------------------------------------------------
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  // ---------------------------------------------------------------------------
  // Controladores de texto (um por campo)
  // ---------------------------------------------------------------------------
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  // Chave do [Form] para validação programática via `formKey.currentState`.
  final _formKey = GlobalKey<FormState>();

  // ---------------------------------------------------------------------------
  // Estado interno
  // ---------------------------------------------------------------------------
  _AuthMode _mode = _AuthMode.signIn;
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  // Largura máxima do card — leitura confortável em telas largas.
  static const double _maxCardWidth = 460;

  @override
  void initState() {
    super.initState();

    // Fade-in de 300 ms com curva easeOut (consistente com [PauseOverlay]).
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: MotionConstants.pauseFadeMs),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: MotionConstants.appearCurve,
      ),
    );
    _fadeController.forward();

    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Helpers de modo
  // ---------------------------------------------------------------------------

  /// Alterna entre os modos de autenticação. Limpa mensagens pendentes
  /// e ignora troca se uma operação estiver em andamento.
  void _setMode(_AuthMode mode) {
    if (_mode == mode || _isLoading) return;
    setState(() {
      _mode = mode;
      _errorMessage = null;
      _infoMessage = null;
    });
  }

  // ---------------------------------------------------------------------------
  // Submit
  // ---------------------------------------------------------------------------

  /// Rótulo do botão principal, dinâmico por modo.
  String get _submitLabel {
    switch (_mode) {
      case _AuthMode.signIn:
        return 'Entrar';
      case _AuthMode.signUp:
        return 'Criar Conta';
      case _AuthMode.recovery:
        return 'Enviar link de recuperação';
    }
  }

  /// Dispara a operação de autenticação correspondente ao [_mode].
  ///
  /// Valida o formulário, bloqueia a UI via [_isLoading], e trata cada
  /// resultado: sucesso em signIn/signUp fecha o overlay e exibe
  /// SnackBar; sucesso em recovery exibe banner verde inline; falha
  /// exibe banner vermelho inline.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = widget.game.context?.authService;
    if (auth == null) {
      setState(() => _errorMessage = 'Serviço de autenticação indisponível.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _infoMessage = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      switch (_mode) {
        case _AuthMode.signIn:
          await _handleSignIn(auth, email, password);
        case _AuthMode.signUp:
          await _handleSignUp(auth, email, password);
        case _AuthMode.recovery:
          await _handleRecovery(auth, email);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Erro de conexão. Tente novamente.';
      });
    }
  }

  Future<void> _handleSignIn(IAuthService auth, String email, String password) async {
    final profile = await auth.signIn(email, password);
    if (!mounted) return;
    if (profile != null) {
      _onAuthSuccess('Bem-vindo, ${profile.name}!');
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Email ou senha inválidos.';
      });
    }
  }

  Future<void> _handleSignUp(IAuthService auth, String email, String password) async {
    final name = _nameController.text.trim();
    final profile = await auth.signUp(email, password, name);
    if (!mounted) return;
    if (profile != null) {
      _onAuthSuccess('Conta criada! Bem-vindo, ${profile.name}!');
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Não foi possível criar a conta. Tente novamente.';
      });
    }
  }

  Future<void> _handleRecovery(IAuthService auth, String email) async {
    await auth.resetPassword(email);
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _infoMessage = 'Verifique seu email — enviamos o link de recuperação.';
    });
  }

  /// Fecha o overlay e exibe um SnackBar de boas-vindas.
  ///
  /// O [ScaffoldMessenger] é resolvido a partir do [BuildContext] do
  /// overlay; o `MaterialApp` raiz fornece um messenger implícito.
  void _onAuthSuccess(String message) {
    widget.game.hideOverlay(LoginScreen.overlayId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: AppColors.surface,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(AppSpacing.lg),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Ações de rodapé
  // ---------------------------------------------------------------------------

  /// "JOGAR SEM CONTA" — emite [GameEvent.quit] para retornar ao menu
  /// e fecha o overlay. O [GameEvent.quit] é idempotente se já estivermos
  /// no [MenuState] (a máquina apenas reapresenta o menu).
  void _onPlayWithoutAccount() {
    widget.game.hideOverlay(LoginScreen.overlayId);
    widget.game.eventBus.emit(GameEvent.quit);
  }

  /// "Voltar" — fecha apenas o overlay de login, preservando o estado
  /// atual do jogo (útil quando o overlay é aberto a partir de outro
  /// contexto, ex: leaderboard).
  void _onBack() {
    widget.game.hideOverlay(LoginScreen.overlayId);
  }

  // ===========================================================================
  // Build
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        // Backdrop fullscreen com surface a 0.85 (padrão dos overlays).
        color: AppColors.surfaceWithOpacity(0.85),
        child: SafeArea(
          // LayoutBuilder + ConstrainedBox(minHeight) garante que o card
          // fique centralizado verticalmente quando o conteúdo é menor
          // que a tela, mas que ainda assim role quando ultrapassa.
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: AppSpacing.screenPadding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _maxCardWidth,
                      ),
                      child: _buildCard(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Card central com `surfaceDeep`, cantos arredondados e borda sutil.
  Widget _buildCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceDeep,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.textMuted.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: AppSpacing.xl),
          _buildModeToggle(),
          const SizedBox(height: AppSpacing.xl),
          _buildForm(),
          const SizedBox(height: AppSpacing.lg),
          _buildFooter(),
        ],
      ),
    );
  }

  /// Header: título dourado + subtítulo contextual.
  Widget _buildHeader() {
    final subtitle = _mode == _AuthMode.recovery
        ? 'Enviaremos um link para o seu email'
        : 'Acesse sua conta para salvar seu progresso';
    return Column(
      children: [
        const Text(
          'QUIZ CRASH',
          style: TextStyle(
            fontFamily: 'Orbitron',
            color: AppColors.gold,
            fontSize: 36,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Toggle "ENTRAR" / "CRIAR CONTA" em estilo segmentado.
  ///
  /// Em recovery, exibe apenas o link "Voltar ao login" para sair do
  /// sub-fluxo de recuperação.
  Widget _buildModeToggle() {
    if (_mode == _AuthMode.recovery) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: _isLoading ? null : () => _setMode(_AuthMode.signIn),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            '< Voltar ao login',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.textMuted.withValues(alpha: 0.3),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: _buildTabButton('ENTRAR', _AuthMode.signIn)),
          Expanded(child: _buildTabButton('CRIAR CONTA', _AuthMode.signUp)),
        ],
      ),
    );
  }

  /// Botão individual do toggle segmentado.
  Widget _buildTabButton(String label, _AuthMode mode) {
    final isActive = _mode == mode;
    return Material(
      color: isActive ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: _isLoading ? null : () => _setMode(mode),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Orbitron',
              color: isActive
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Formulário
  // ---------------------------------------------------------------------------

  Widget _buildForm() {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_mode == _AuthMode.signUp) ...[
            _buildNameField(),
            const SizedBox(height: AppSpacing.md),
          ],
          _buildEmailField(),
          if (_mode != _AuthMode.recovery) ...[
            const SizedBox(height: AppSpacing.md),
            _buildPasswordField(),
            if (_mode == _AuthMode.signIn) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => _setMode(_AuthMode.recovery),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Esqueceu a senha?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            _StatusBanner(
              message: _errorMessage!,
              color: AppColors.danger,
              icon: Icons.error_outline,
            ),
          ],
          if (_infoMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            _StatusBanner(
              message: _infoMessage!,
              color: AppColors.primary,
              icon: Icons.check_circle_outline,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      enabled: !_isLoading,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      autocorrect: false,
      style: _inputTextStyle(),
      cursorColor: AppColors.primary,
      decoration: _inputDecoration(
        label: 'Nome',
        hint: 'Como você quer ser chamado',
        icon: Icons.person_outline,
      ),
      validator: (value) {
        final trimmed = (value ?? '').trim();
        if (trimmed.length < 2) {
          return 'Nome deve ter pelo menos 2 caracteres';
        }
        return null;
      },
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      enabled: !_isLoading,
      keyboardType: TextInputType.emailAddress,
      textInputAction: _mode == _AuthMode.recovery
          ? TextInputAction.done
          : TextInputAction.next,
      autocorrect: false,
      autofillHints: const [AutofillHints.email],
      style: _inputTextStyle(),
      cursorColor: AppColors.primary,
      decoration: _inputDecoration(
        label: 'Email',
        hint: 'seu@email.com',
        icon: Icons.alternate_email,
      ),
      validator: (value) {
        final trimmed = (value ?? '').trim();
        if (trimmed.isEmpty) return 'Email obrigatório';
        if (!trimmed.contains('@')) return 'Email inválido';
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      enabled: !_isLoading,
      obscureText: true,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      autofillHints: const [AutofillHints.password],
      style: _inputTextStyle(),
      cursorColor: AppColors.primary,
      decoration: _inputDecoration(
        label: 'Senha',
        hint: 'Mínimo 6 caracteres',
        icon: Icons.lock_outline,
      ),
      validator: (value) {
        final v = value ?? '';
        if (v.isEmpty) return 'Senha obrigatória';
        if (v.length < 6) return 'Senha deve ter pelo menos 6 caracteres';
        return null;
      },
      onFieldSubmitted: (_) {
        if (!_isLoading) _submit();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Estilo dos campos
  // ---------------------------------------------------------------------------

  TextStyle _inputTextStyle() {
    return const TextStyle(
      fontFamily: 'Inter',
      color: AppColors.textPrimary,
      fontSize: 16,
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    final defaultBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: AppColors.textMuted.withValues(alpha: 0.4),
      ),
    );
    return InputDecoration(
      filled: true,
      fillColor: AppColors.surfaceDeep,
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
      labelStyle: const TextStyle(
        fontFamily: 'Inter',
        color: AppColors.textSecondary,
        fontSize: 14,
      ),
      hintStyle: const TextStyle(
        fontFamily: 'Inter',
        color: AppColors.textMuted,
        fontSize: 14,
      ),
      floatingLabelStyle: const TextStyle(
        fontFamily: 'Inter',
        color: AppColors.primary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      border: defaultBorder,
      enabledBorder: defaultBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.danger, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      errorStyle: const TextStyle(
        fontFamily: 'Inter',
        color: AppColors.danger,
        fontSize: 12,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Botão de submit
  // ---------------------------------------------------------------------------

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submit,
      style: AppButtonStyles.primary,
      child: _isLoading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.textPrimary,
                ),
              ),
            )
          : Text(
              _submitLabel,
              style: const TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // Rodapé
  // ---------------------------------------------------------------------------

  Widget _buildFooter() {
    return Column(
      children: [
        // Divisor visual entre o formulário principal e os botões
        // de saída/alternativa.
        Container(
          height: 1,
          color: AppColors.textMuted.withValues(alpha: 0.2),
        ),
        const SizedBox(height: AppSpacing.lg),
        // "JOGAR SEM CONTA" — estilo secondary (baixo-ênfase, translúcido).
        // Emite GameEvent.quit para retornar ao menu; também fecha o
        // overlay diretamente para garantir transição visual imediata.
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _onPlayWithoutAccount,
            style: AppButtonStyles.secondary,
            child: const Text('JOGAR SEM CONTA'),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // "Voltar" — estilo outlined (apenas borda, sem preenchimento).
        // Apenas fecha o overlay; não altera o estado do jogo.
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isLoading ? null : _onBack,
            style: AppButtonStyles.outlined,
            child: const Text('Voltar'),
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// Widgets auxiliares
// ===========================================================================

/// Banner de status (erro ou informação) exibido abaixo do formulário.
///
/// Mostra um ícone à esquerda e a mensagem à direita, com fundo
/// translúcido da cor apropriada (vermelho para erro, verde para
/// sucesso) e borda sutil. Usado para feedback inline sem snackbar.
class _StatusBanner extends StatelessWidget {
  final String message;
  final Color color;
  final IconData icon;

  const _StatusBanner({
    required this.message,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'Inter',
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
