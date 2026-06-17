import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'button_styles.dart';
import 'motion_constants.dart';

/// Tema escuro customizado do Quiz Crash (Material 3).
///
/// Sistema de fontes:
///   - **Inter** (padrão): menus, instruções, diálogos, corpo de texto.
///   - **Orbitron**: títulos, HUD, pontuação, texto de destaque do jogo.
///   - **JetBrains Mono**: registrada para futuro overlay de debug / contadores.
///
/// Usa [ColorScheme.dark] como base e sobrepõe [TextTheme] com as
/// três fontes customizadas. [FontFeature.tabularFigures] é aplicado
/// nos textos de HUD/score para que números mantenham largura fixa
/// e não "dancem" durante atualizações rápidas.
class QuizCrashTheme {
  QuizCrashTheme._();

  /// Retorna o [ThemeData] escuro completo para o [MaterialApp].
  static ThemeData get dark {
    const colorScheme = ColorScheme.dark();

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Inter',
      textTheme: TextTheme(
        // ── Títulos (Orbitron Bold) ──
        // Usados em overlays de menu, game over, pause, etc.
        displayLarge: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 48,
          letterSpacing: 4,
          color: AppColors.textPrimary,
        ),
        displayMedium: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 42,
          letterSpacing: 3,
          color: AppColors.textPrimary,
        ),
        displaySmall: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 40,
          color: AppColors.textPrimary,
        ),

        // ── HUD / Score (Orbitron Bold, tabular figures) ──
        // tabularFigures garante que números não desloquem o layout
        // durante atualizações rápidas de score e timer.
        headlineLarge: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 48,
          fontFeatures: [FontFeature.tabularFigures()],
          color: Colors.amber,
        ),
        headlineMedium: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 28,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
        headlineSmall: const TextStyle(
          fontFamily: 'Orbitron',
          fontWeight: FontWeight.w700,
          fontSize: 24,
          fontFeatures: [FontFeature.tabularFigures()],
          color: AppColors.textPrimary,
        ),

        // ── Rótulos de botões (Inter SemiBold) ──
        // Usados nos botões de resposta (A/B/C/D) e botões de ação.
        labelLarge: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 24,
          color: AppColors.textPrimary,
        ),
        labelMedium: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: AppColors.textPrimary,
        ),
        labelSmall: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18,
          color: AppColors.textPrimary,
        ),

        // ── Corpo / Instruções (Inter Regular) ──
        // Texto corrido: enunciado da pergunta, instruções, feedback.
        bodyLarge: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 20,
          color: AppColors.textPrimary,
        ),
        bodyMedium: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 18,
          color: AppColors.textPrimary,
        ),
        bodySmall: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 14,
          color: AppColors.textSecondary,
        ),

        // ── Labels / Chips (Inter SemiBold) ──
        // Usados para texto secundário como indicadores de fase.
        titleMedium: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: AppColors.textSecondary,
        ),
        titleSmall: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: AppColors.textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: AppButtonStyles.primary),
      outlinedButtonTheme: OutlinedButtonThemeData(style: AppButtonStyles.outlined),
    );
  }
}
