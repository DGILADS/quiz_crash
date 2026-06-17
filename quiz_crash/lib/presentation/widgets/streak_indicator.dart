import 'package:flutter/material.dart';

/// Indicador de sequência de acertos consecutivos (streak) e
/// multiplicador de pontuação.
///
/// Regras visuais:
///   - `streak == 0` → completamente invisível ([SizedBox.shrink]).
///   - `streak >= 1` → exibe "\u{1F525} x{streak}" em laranja.
///   - `multiplier > 1` → exibe adicionalmente "{multiplier}x" em dourado.
///   - Uma animação de escala (elasticOut) é disparada sempre que o
///     streak incrementa, dando feedback visual ao jogador.
///
/// O streak é resetado para 0 quando o jogador erra uma resposta. O cap
/// visual é definido pela lógica de [ScoreService] — este widget apenas
/// renderiza o valor recebido.
///
/// Usado por [HudOverlay] na barra superior durante o jogo.
class StreakIndicator extends StatefulWidget {
  final int streak;
  final double multiplier;

  const StreakIndicator({
    super.key,
    required this.streak,
    required this.multiplier,
  });

  @override
  State<StreakIndicator> createState() => _StreakIndicatorState();
}

class _StreakIndicatorState extends State<StreakIndicator>
    with SingleTickerProviderStateMixin {
  AnimationController? _scaleController;
  Animation<double>? _scaleAnimation;
  int _lastStreak = 0;

  /// Detecta quando o streak incrementa e dispara a animação de escala.
  ///
  /// Compara o streak atual com o anterior ([_lastStreak]). Só anima
  /// quando há incremento positivo (streak > 0 e maior que antes).
  @override
  void didUpdateWidget(StreakIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.streak > _lastStreak && widget.streak > 0) {
      _playScaleUp();
    }
    _lastStreak = widget.streak;
  }

  /// Dispara a animação de escala (0.8 → 1.0) com curva elasticOut.
  ///
  /// Recria o [AnimationController] a cada chamada para permitir
  /// re-animação em incrementos consecutivos de streak.
  void _playScaleUp() {
    _scaleController?.dispose();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController!, curve: Curves.elasticOut),
    );
    _scaleController!.forward();
    setState(() {});
  }

  /// Libera o controlador de animação ao remover o widget da árvore.
  @override
  void dispose() {
    _scaleController?.dispose();
    super.dispose();
  }

  /// Renderiza o indicador de streak: invisível se streak < 1,
  /// caso contrário mostra ícone de fogo + contagem + multiplicador.
  ///
  /// Quando a animação de escala está ativa, envolve o conteúdo em
  /// [ListenableBuilder] + [Transform.scale] para aplicar a animação.
  @override
  Widget build(BuildContext context) {
    // Streak 0 = invisível (sem acertos consecutivos).
    if (widget.streak < 1) {
      return const SizedBox.shrink();
    }

    // Valor atual da animação de escala (1.0 = tamanho normal).
    final scale = _scaleAnimation?.value ?? 1.0;

    // Conteúdo base: ícone de fogo + contagem do streak.
    // Se houver multiplicador > 1, exibe também o multiplicador em dourado.
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
          Text(
            '\u{1F525} x${widget.streak}',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: Colors.orange,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
        ),
        // Multiplicador só aparece quando > 1 (ex.: "2x", "3x").
        if (widget.multiplier > 1) ...[
          const SizedBox(width: 8),
          Text(
            '${widget.multiplier}x',
            style: const TextStyle(
              fontFamily: 'Orbitron',
              color: Color(0xFFFFD700), // Dourado para destaque.
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );

    // Sem animação ativa, retorna o conteúdo diretamente.
    if (_scaleController == null) return content;

    // Com animação ativa, envolve em ListenableBuilder + Transform.scale
    // para aplicar a animação de escala sem rebuild desnecessário.
    return ListenableBuilder(
      listenable: _scaleController!,
      builder: (context, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: content,
    );
  }
}
