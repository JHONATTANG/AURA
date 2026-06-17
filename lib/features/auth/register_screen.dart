import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aura/shared/icons.dart';

import '../../shared/shared.dart';
import 'auth_controller.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_pass.text.length < 8) {
      setState(() => _error = 'La contraseña debe tener al menos 8 caracteres.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(_name.text.trim(), _email.text.trim(), _pass.text);
      if (mounted) {
        AppFeedback.snack(context, 'Cuenta creada. Revisa tu correo para verificarla.');
        context.go('/home');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AuraSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(controller: _name, label: 'Nombre completo', icon: LucideIcons.user),
            const SizedBox(height: AuraSpacing.lg),
            AppTextField(
                controller: _email,
                label: 'Correo',
                icon: LucideIcons.mail,
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: AuraSpacing.lg),
            AppTextField(
                controller: _pass, label: 'Contraseña', icon: LucideIcons.lock, obscure: true),
            if (_error != null) InlineError(_error!),
            const SizedBox(height: AuraSpacing.xl),
            PrimaryButton(label: 'Registrarme', loading: _loading, onPressed: _register),
          ],
        ),
      ),
    );
  }
}
