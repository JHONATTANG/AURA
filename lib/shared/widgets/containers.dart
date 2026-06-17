import 'package:flutter/material.dart';

import '../theme/aura_colors.dart';
import '../theme/aura_spacing.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? accent;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AuraSpacing.lg),
    this.onTap,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AuraRadii.lg),
            border: Border.all(color: accent ?? c.border, width: accent != null ? 1.2 : 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Card con leve gradiente (glassmorphism, conservado del front).
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const GlassCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(AuraSpacing.lg)});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.surface, c.surface.withValues(alpha: 0.02)],
        ),
        borderRadius: BorderRadius.circular(AuraRadii.lg),
        border: Border.all(color: c.border),
      ),
      child: child,
    );
  }
}

class Section extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  const Section(
      {super.key, required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
              left: AuraSpacing.xs, bottom: AuraSpacing.sm, top: AuraSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title.toUpperCase(),
                  style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 11,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600)),
              if (trailing != null) trailing!,
            ],
          ),
        ),
        child,
      ],
    );
  }
}
