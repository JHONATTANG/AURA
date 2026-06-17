import 'package:flutter/material.dart';

/// Tokens de color de AURA (MCD §9.1) expuestos como ThemeExtension para que
/// TODO componente shared cambie de tema automáticamente (MCD §10).
@immutable
class AuraColors extends ThemeExtension<AuraColors> {
  final Color bgBase;
  final Color bgElevated;
  final Color surface;
  final Color border;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color warning;
  final Color danger;
  final Color success;

  const AuraColors({
    required this.bgBase,
    required this.bgElevated,
    required this.surface,
    required this.border,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.warning,
    required this.danger,
    required this.success,
  });

  /// Tema oscuro: base neón conservada del front (MCD §9.1).
  static const dark = AuraColors(
    bgBase: Color(0xFF0F1117),
    bgElevated: Color(0xFF1A1D29),
    surface: Color(0x14FFFFFF), // blanco 8%
    border: Color(0x1AFFFFFF), // blanco 10%
    accentPrimary: Color(0xFF39FF14),
    accentSecondary: Color(0xFF00E5FF),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF6B7280),
    warning: Color(0xFFFFB020),
    danger: Color(0xFFFF4D4D),
    success: Color(0xFF39FF14),
  );

  /// Tema claro derivado, contraste AA (MCD §9.1).
  static const light = AuraColors(
    bgBase: Color(0xFFF4F6F8),
    bgElevated: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    border: Color(0x14000000), // negro 8%
    accentPrimary: Color(0xFF1FA31F),
    accentSecondary: Color(0xFF0094C6),
    textPrimary: Color(0xFF0F1117),
    textSecondary: Color(0xFF4B5563),
    textMuted: Color(0xFF9CA3AF),
    warning: Color(0xFFB26A00),
    danger: Color(0xFFC62828),
    success: Color(0xFF1FA31F),
  );

  Color healthColor(String health) => switch (health) {
        'warning' => warning,
        'error' => danger,
        _ => success,
      };

  @override
  AuraColors copyWith({
    Color? bgBase,
    Color? bgElevated,
    Color? surface,
    Color? border,
    Color? accentPrimary,
    Color? accentSecondary,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? warning,
    Color? danger,
    Color? success,
  }) {
    return AuraColors(
      bgBase: bgBase ?? this.bgBase,
      bgElevated: bgElevated ?? this.bgElevated,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      success: success ?? this.success,
    );
  }

  @override
  AuraColors lerp(ThemeExtension<AuraColors>? other, double t) {
    if (other is! AuraColors) return this;
    return AuraColors(
      bgBase: Color.lerp(bgBase, other.bgBase, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      success: Color.lerp(success, other.success, t)!,
    );
  }
}

/// Acceso ergonómico: `context.colors`.
extension AuraColorsX on BuildContext {
  AuraColors get colors => Theme.of(this).extension<AuraColors>()!;
}
