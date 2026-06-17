import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../shared/shared.dart';
import 'auth_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    // Espera a que AuthController termine init().
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    var st = ref.read(authControllerProvider);
    var tries = 0;
    while (!st.initialized && tries < 20) {
      await Future.delayed(const Duration(milliseconds: 100));
      st = ref.read(authControllerProvider);
      tries++;
    }
    if (!mounted) return;
    context.go(st.isLoggedIn ? '/home' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [c.bgBase, c.bgElevated, c.bgBase],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [c.accentPrimary, c.accentSecondary]),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(Icons.eco, size: 52, color: Colors.black87),
              ),
              const SizedBox(height: 24),
              Text('AURA',
                  style: TextStyle(
                      color: c.textPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4)),
              const SizedBox(height: 8),
              Text('Incubadoras Inteligentes',
                  style: TextStyle(color: c.textSecondary)),
              const SizedBox(height: 32),
              CircularProgressIndicator(color: c.accentPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
