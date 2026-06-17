import 'app/bootstrap.dart';
import 'core/env/app_env.dart';

/// Entorno DEV — backend de desarrollo real (requiere credenciales, ver README).
/// Ejecuta:  flutter run -t lib/main_dev.dart --dart-define-from-file=env/dev.json
void main() => bootstrap(EnvConfig.dev());
