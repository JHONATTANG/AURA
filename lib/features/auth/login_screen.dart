import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../core/env/app_env.dart';
import '../../shared/shared.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController(
      text: Env.config.useMocks ? 'demo@aura.app' : '');
  final _pass = TextEditingController(text: Env.config.useMocks ? 'demo1234' : '');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).login(_email.text.trim(), _pass.text);
      if (mounted) context.go('/home');
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AuraSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GlassCard(
                padding: const EdgeInsets.all(AuraSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.eco, size: 48, color: c.accentPrimary),
                    const SizedBox(height: AuraSpacing.md),
                    Text('Bienvenido a AURA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: c.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: AuraSpacing.xl),
                    AppTextField(
                      controller: _email,
                      label: 'Correo',
                      hint: 'tucorreo@ejemplo.com',
                      icon: LucideIcons.mail,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: AuraSpacing.lg),
                    AppTextField(
                      controller: _pass,
                      label: 'Contraseña',
                      hint: '••••••••',
                      icon: LucideIcons.lock,
                      obscure: true,
                    ),
                    if (_error != null) InlineError(_error!),
                    const SizedBox(height: AuraSpacing.lg),
                    PrimaryButton(label: 'Ingresar', loading: _loading, onPressed: _login),
                    const SizedBox(height: AuraSpacing.sm),
                    TextButton(
                      onPressed: () => context.push('/forgot'),
                      child: Text('¿Olvidaste tu contraseña?',
                          style: TextStyle(color: c.textSecondary)),
                    ),
                    TextButton(
                      onPressed: () => context.push('/register'),
                      child: Text('Crear cuenta nueva',
                          style: TextStyle(color: c.accentPrimary)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
