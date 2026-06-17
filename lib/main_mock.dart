import 'app/bootstrap.dart';
import 'core/env/app_env.dart';

/// Entorno MOCK — datos simulados, sin conexiones.
/// Ejecuta:  flutter run -t lib/main_mock.dart
void main() => bootstrap(EnvConfig.mock());
