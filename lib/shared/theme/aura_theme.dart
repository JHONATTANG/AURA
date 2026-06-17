import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'aura_colors.dart';
import 'aura_spacing.dart';

/// Construye los ThemeData claro y oscuro desde los tokens (MCD §9, §10).
class AuraTheme {
  static ThemeData light() => _build(AuraColors.light, Brightness.light);
  static ThemeData dark() => _build(AuraColors.dark, Brightness.dark);

  static ThemeData _build(AuraColors c, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: c.textPrimary,
      displayColor: c.textPrimary,
    );

    return base.copyWith(
      scaffoldBackgroundColor: c.bgBase,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.accentPrimary,
        brightness: brightness,
        primary: c.accentPrimary,
        secondary: c.accentSecondary,
        surface: c.bgElevated,
        error: c.danger,
      ),
      extensions: [c],
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: c.bgBase,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
            fontSize: 20, fontWeight: FontWeight.w600, color: c.textPrimary),
        iconTheme: IconThemeData(color: c.textPrimary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        hintStyle: TextStyle(color: c.textMuted),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AuraSpacing.lg, vertical: AuraSpacing.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.md),
          borderSide: BorderSide(color: c.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.md),
          borderSide: BorderSide(color: c.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.md),
          borderSide: BorderSide(color: c.accentPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.md),
          borderSide: BorderSide(color: c.danger),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.accentPrimary,
          foregroundColor: brightness == Brightness.dark
              ? const Color(0xFF0F1117)
              : Colors.white,
          padding: const EdgeInsets.symmetric(vertical: AuraSpacing.lg),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AuraRadii.md)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      dividerColor: c.border,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.bgElevated,
        contentTextStyle: TextStyle(color: c.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
