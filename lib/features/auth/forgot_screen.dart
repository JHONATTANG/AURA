import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../data/providers.dart';
import '../../shared/shared.dart';

class ForgotScreen extends ConsumerStatefulWidget {
  const ForgotScreen({super.key});
  @override
  ConsumerState<ForgotScreen> createState() => _ForgotScreenState();
}

class _ForgotScreenState extends ConsumerState<ForgotScreen> {
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).forgotPassword(_email.text.trim());
      setState(() => _sent = true);
    } catch (e) {
      if (mounted) AppFeedback.failure(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: Padding(
        padding: const EdgeInsets.all(AuraSpacing.xl),
        child: _sent
            ? EmptyState(
                icon: Icons.mark_email_read,
                title: 'Revisa tu correo',
                message:
                    'Si el correo existe, enviamos un enlace para restablecer tu contraseña.',
                ctaLabel: 'Volver al inicio',
                onCta: () => context.go('/login'),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Ingresa tu correo y te enviaremos un enlace de recuperación.',
                      style: TextStyle(color: c.textSecondary)),
                  const SizedBox(height: AuraSpacing.xl),
                  AppTextField(
                      controller: _email,
                      label: 'Correo',
                      icon: LucideIcons.mail,
                      keyboardType: TextInputType.emailAddress),
                  const SizedBox(height: AuraSpacing.xl),
                  PrimaryButton(label: 'Enviar enlace', loading: _loading, onPressed: _send),
                ],
              ),
      ),
    );
  }
}
