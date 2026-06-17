import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env/app_env.dart';
import 'aura_app.dart';

/// Punto de arranque común para los tres entornos (MCD §2, README.md).
void bootstrap(EnvConfig config) {
  WidgetsFlutterBinding.ensureInitialized();
  Env.config = config;
  runApp(const ProviderScope(child: AuraApp()));
}
