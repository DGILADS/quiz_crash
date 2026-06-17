import 'package:flutter/material.dart';

import 'package:quiz_crash/domain/enums/game_event.dart' show GameEvent;
import 'package:quiz_crash/presentation/game/quiz_crash_game.dart'
    show QuizCrashGame;

/// Overlay de erro em tela cheia exibido quando a inicialização do jogo falha.
///
/// Visível apenas durante [ErrorState]. Disparado por [GameEvent.error],
/// geralmente quando o carregamento de perguntas ou configuração falha.
/// Exemplo comum: `questions_en.json` contém array vazio, fazendo o jogo
/// cair em [ErrorState] por falta de perguntas no idioma selecionado.
///
/// A mensagem de erro vem de [QuizCrashGame.lastErrorMessage], populada
/// pelo [LoadingState] quando [GameContextFactory.create] lança exceção.
///
/// Layout:
///   - Fundo preto com 85% de opacidade.
///   - Ícone de erro (error_outline, vermelho, 64 px).
///   - Título "Erro ao carregar o jogo" (fonte Orbitron, 28 px).
///   - Caixa com a mensagem de erro detalhada (fonte Inter, 14 px).
///   - Botão "Tentar Novamente" → emite [GameEvent.loaded] (retry).
///   - Botão "Voltar" → emite [GameEvent.quit] (retorna ao menu).
class ErrorOverlay extends StatelessWidget {
  /// Referência ao jogo para acessar a mensagem de erro e o [GameEventBus].
  final QuizCrashGame game;

  const ErrorOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    // Fallback para mensagem genérica se lastErrorMessage estiver vazia.
    final message = game.lastErrorMessage.isNotEmpty
        ? game.lastErrorMessage
        : 'Erro desconhecido';

    return Container(
      // Fundo escuro com 85% de opacidade para destaque máximo.
      color: Colors.black.withValues(alpha: 0.85),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ícone de erro grande e visível.
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 64),
              const SizedBox(height: 24),
              // Título do erro em fonte Orbitron.
              const Text(
                'Erro ao carregar o jogo',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // Caixa com mensagem detalhada do erro.
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),
              // Linha de botões de ação.
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Botão "Tentar Novamente" — emite GameEvent.loaded.
                  // No ErrorState, GameEvent.loaded retorna ao LoadingState
                  // para tentar carregar as perguntas novamente.
                  ElevatedButton(
                    onPressed: () => game.eventBus.emit(GameEvent.loaded),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Tentar Novamente'),
                  ),
                  const SizedBox(width: 16),
                  // Botão "Voltar" — emite GameEvent.quit.
                  // Retorna ao MenuState, permitindo trocar de idioma.
                  OutlinedButton(
                    onPressed: () => game.eventBus.emit(GameEvent.quit),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white30),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Voltar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
