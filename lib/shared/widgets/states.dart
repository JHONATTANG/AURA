import 'package:flutter/material.dart';
import 'package:aura/shared/icons.dart';

import '../theme/aura_colors.dart';
import '../theme/aura_spacing.dart';
import 'buttons.dart';

/// Estados transversales obligatorios (MCD §6, regla anti-vacío).

class LoadingState extends StatelessWidget {
  final String? label;
  const LoadingState({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: c.accentPrimary),
          if (label != null) ...[
            const SizedBox(height: AuraSpacing.lg),
            Text(label!, style: TextStyle(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? ctaLabel;
  final VoidCallback? onCta;

  const EmptyState({
    super.key,
    this.icon = LucideIcons.inbox,
    required this.title,
    required this.message,
    this.ctaLabel,
    this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AuraSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: c.textMuted),
            const SizedBox(height: AuraSpacing.lg),
            Text(title,
                style: TextStyle(
                    color: c.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: AuraSpacing.sm),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary)),
            if (ctaLabel != null) ...[
              const SizedBox(height: AuraSpacing.xl),
              PrimaryButton(label: ctaLabel!, onPressed: onCta),
            ],
          ],
        ),
      ),
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorStateView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AuraSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.alertTriangle, size: 48, color: c.danger),
            const SizedBox(height: AuraSpacing.lg),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textPrimary)),
            if (onRetry != null) ...[
              const SizedBox(height: AuraSpacing.xl),
              SecondaryButton(
                  label: 'Reintentar',
                  icon: LucideIcons.refreshCw,
                  onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}
