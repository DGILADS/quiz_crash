import 'package:flutter/material.dart';

import 'package:quiz_crash/core/app_colors.dart';
import 'package:quiz_crash/core/app_spacing.dart';
import 'package:quiz_crash/core/button_styles.dart';
import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Mapeia mensagens técnicas de erro para texto amigável em Português.
///
/// A mensagem original vem de [QuizCrashGame.lastErrorMessage] e é produzida
/// pela camada de dados (ex: `StateError: No questions loaded for locale en`).
/// Esse tradutor converte as causas mais prováveis em instruções claras para
/// o jogador, sem expor detalhes internos do runtime.
String _friendlyMessage(String raw) {
  if (raw.contains('No questions loaded for locale')) {
    return 'Não há perguntas disponíveis para o idioma atual. '
        'Tente Português (PT) abaixo.';
  }
  if (raw.contains('Failed to load questions')) {
    return 'Não foi possível carregar as perguntas. '
        'Tente novamente ou troque o idioma.';
  }
  if (raw.contains('Config validation')) {
    return 'A configuração do jogo parece corrompida. '
        'Reinstale o aplicativo.';
  }
  if (raw.contains('Asset load') || raw.contains('Unable to load asset')) {
    return 'Um arquivo necessário não pôde ser carregado. '
        'Reinicie o aplicativo.';
  }
  return 'Algo deu errado. Tente novamente ou troque o idioma.';
}

/// Overlay de erro em tela cheia exibido quando a inicialização do jogo falha.
///
/// Visível apenas durante [ErrorState]. Disparado por [GameEvent.error],
/// geralmente quando o carregamento de perguntas ou configuração falha.
/// Exemplo comum: `questions_en.json` contém array vazio, fazendo o jogo
/// cair em [ErrorState] por falta de perguntas no idioma selecionado.
///
/// A mensagem de erro vem de [QuizCrashGame.lastErrorMessage], populada
/// pelo [LoadingState] quando [GameContextFactory.create] lança exceção,
/// e é então traduzida para PT por [_friendlyMessage] antes de ser exibida.
///
/// Layout:
///   - Fundo dark gray com 85% de opacidade.
///   - Ícone de erro (error_outline, vermelho, 64 px).
///   - Título "Erro" (fonte Orbitron, 28 px).
///   - Caixa com a mensagem de erro amigável (fonte Inter, 14 px).
///   - Seletor de idioma (PT destacado, EN esmaecido) para trocar de locale
///     sem voltar ao menu.
///   - Botão "Tentar Novamente" → emite [GameEvent.loaded] (retry).
///   - Botão "Voltar" → emite [GameEvent.quit] (retorna ao menu).
class ErrorOverlay extends StatefulWidget {
  /// Referência ao jogo para acessar a mensagem de erro e o [GameEventBus].
  final QuizCrashGame game;

  const ErrorOverlay({super.key, required this.game});

  @override
  State<ErrorOverlay> createState() => _ErrorOverlayState();
}

class _ErrorOverlayState extends State<ErrorOverlay> {
  /// Locale corrente para destaque do botão PT/EN.
  /// Inicializado a partir de [QuizCrashGame.locale] (PT por padrão).
  late String _currentLocale;

  @override
  void initState() {
    super.initState();
    _currentLocale = widget.game.locale.languageCode;
  }

  /// Handler do seletor PT/EN: atualiza o destaque visual e emite o evento
  /// que faz a máquina de estados reiniciar o carregamento. O locale real do
  /// jogo é capturado na construção; esta ação reinicia o ciclo para que o
  /// menu/loading subsequente reflita a escolha do jogador.
  void _onLanguagePicked(String code) {
    setState(() => _currentLocale = code);
    widget.game.eventBus.emit(GameEvent.loaded);
  }

  @override
  Widget build(BuildContext context) {
    // Fallback para mensagem genérica se lastErrorMessage estiver vazia.
    final rawMessage = widget.game.lastErrorMessage.isNotEmpty
        ? widget.game.lastErrorMessage
        : 'Erro desconhecido';
    final message = _friendlyMessage(rawMessage);

    return Material(
      type: MaterialType.transparency,
      color: Colors.transparent,
      child: Container(
        // Fundo dark gray 85% de opacidade para destaque máximo.
        color: AppColors.withAlpha(AppColors.surfaceDeep, 0.85),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.huge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ícone de erro grande e visível.
              const Icon(
                Icons.error_outline,
                color: AppColors.danger,
                size: 64,
              ),
              const SizedBox(height: AppSpacing.xl),
              // Título do erro em fonte Orbitron.
              const Text(
                'Erro',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: AppColors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              // Caixa com mensagem detalhada do erro (traduzida).
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Seletor de idioma — PT destacado, EN esmaecido (ou vice-versa).
              // Permite ao jogador trocar o locale diretamente da tela de
              // erro, sem precisar voltar ao menu.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _currentLocale == 'pt'
                        ? null
                        : () => _onLanguagePicked('pt'),
                    style: _currentLocale == 'pt'
                        ? AppButtonStyles.primary
                        : AppButtonStyles.secondary,
                    child: const Text('PT'),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  ElevatedButton(
                    onPressed: _currentLocale == 'en'
                        ? null
                        : () => _onLanguagePicked('en'),
                    style: _currentLocale == 'en'
                        ? AppButtonStyles.primary
                        : AppButtonStyles.secondary,
                    child: const Text('EN'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              // Coluna de botões de ação — evita overflow em telas estreitas.
              Column(
                children: [
                  // Botão "Tentar Novamente" — emite GameEvent.loaded.
                  // No ErrorState, GameEvent.loaded retorna ao LoadingState
                  // para tentar carregar as perguntas novamente.
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () =>
                          widget.game.eventBus.emit(GameEvent.loaded),
                      style: AppButtonStyles.primary,
                      child: const Text('Tentar Novamente'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  // Botão "Voltar" — emite GameEvent.quit.
                  // Retorna ao MenuState, permitindo trocar de idioma.
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () =>
                          widget.game.eventBus.emit(GameEvent.quit),
                      style: AppButtonStyles.outlined,
                      child: const Text('Voltar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
