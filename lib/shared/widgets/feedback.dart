import 'package:flutter/material.dart';

import '../../core/result.dart';
import '../theme/aura_colors.dart';

class AppFeedback {
  AppFeedback._();

  static void snack(BuildContext context, String message, {bool error = false}) {
    final c = context.colors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? c.danger : c.bgElevated,
      ),
    );
  }

  static void failure(BuildContext context, Object e) {
    final msg = e is FailureException ? e.failure.message : e.toString();
    snack(context, msg, error: true);
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String confirmLabel = 'Confirmar',
    bool destructive = false,
  }) async {
    final c = context.colors;
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.bgElevated,
        title: Text(title, style: TextStyle(color: c.textPrimary)),
        content: Text(message, style: TextStyle(color: c.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: TextStyle(color: c.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel,
                style: TextStyle(color: destructive ? c.danger : c.accentPrimary)),
          ),
        ],
      ),
    );
    return res ?? false;
  }
}
