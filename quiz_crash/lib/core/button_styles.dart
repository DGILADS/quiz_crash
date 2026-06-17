import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Button style tokens — every button in the app uses one of these.
class AppButtonStyles {
  AppButtonStyles._();

  static final RoundedRectangleBorder _baseShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  );

  // Primary CTA (green, Orbitron, 20px, 24x12 padding).
  static final ButtonStyle primary = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.textPrimary,
    padding: AppSpacing.buttonPadding,
    textStyle: const TextStyle(
      fontFamily: 'Orbitron',
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    shape: _baseShape,
  );

  // Large primary (used for the main menu "JOGAR" button).
  static final ButtonStyle large = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: AppColors.textPrimary,
    padding: AppSpacing.largeButtonPadding,
    textStyle: const TextStyle(
      fontFamily: 'Orbitron',
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),
    shape: _baseShape,
  );

  // Destructive action (red).
  static final ButtonStyle danger = ElevatedButton.styleFrom(
    backgroundColor: AppColors.danger,
    foregroundColor: AppColors.textPrimary,
    padding: AppSpacing.buttonPadding,
    textStyle: const TextStyle(
      fontFamily: 'Orbitron',
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
    shape: _baseShape,
  );

  // Secondary (low-emphasis, semi-transparent white).
  static final ButtonStyle secondary = ElevatedButton.styleFrom(
    backgroundColor: AppColors.textDisabled,
    foregroundColor: AppColors.textPrimary,
    padding: AppSpacing.buttonPadding,
    textStyle: const TextStyle(
      fontFamily: 'Orbitron',
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    shape: _baseShape,
  );

  // Outlined.
  static final ButtonStyle outlined = OutlinedButton.styleFrom(
    foregroundColor: AppColors.textSecondary,
    side: const BorderSide(color: AppColors.textMuted),
    padding: AppSpacing.buttonPadding,
    textStyle: const TextStyle(
      fontFamily: 'Orbitron',
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    shape: _baseShape,
  );
}
