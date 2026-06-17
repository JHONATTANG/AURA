import 'package:flutter/material.dart';
import 'package:aura/shared/icons.dart';

import '../theme/aura_colors.dart';
import '../theme/aura_spacing.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(label, style: TextStyle(color: c.textSecondary, fontSize: 13)),
        ),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: TextStyle(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: icon != null ? Icon(icon, color: c.textMuted, size: 20) : null,
          ),
        ),
      ],
    );
  }
}

class InlineError extends StatelessWidget {
  final String message;
  const InlineError(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AuraSpacing.sm),
      child: Row(
        children: [
          Icon(LucideIcons.alertCircle, size: 16, color: c.danger),
          const SizedBox(width: 6),
          Expanded(child: Text(message, style: TextStyle(color: c.danger, fontSize: 13))),
        ],
      ),
    );
  }
}

class AppToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;
  const AppToggleRow(
      {super.key,
      required this.label,
      required this.value,
      required this.onChanged,
      this.icon});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        if (icon != null) ...[Icon(icon, size: 18, color: c.textSecondary), const SizedBox(width: 10)],
        Expanded(child: Text(label, style: TextStyle(color: c.textPrimary))),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: c.accentPrimary,
        ),
      ],
    );
  }
}

class AppSliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String unit;
  final ValueChanged<double> onChanged;
  const AppSliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.unit = '',
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: c.textSecondary, fontSize: 13)),
            Text('${value.toStringAsFixed(0)}$unit',
                style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: c.accentPrimary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class SegmentedControl<T> extends StatelessWidget {
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;
  const SegmentedControl(
      {super.key,
      required this.options,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(AuraRadii.md),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          for (final (v, label) in options)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(v),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: v == value ? c.accentPrimary.withValues(alpha: 0.18) : Colors.transparent,
                    borderRadius: BorderRadius.circular(AuraRadii.sm),
                  ),
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: v == value ? c.accentPrimary : c.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
