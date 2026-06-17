import 'app/bootstrap.dart';
import 'core/env/app_env.dart';

/// Entrypoint por defecto = MOCK, para `flutter run` inmediato sin credenciales.
/// Para dev/prod usa lib/main_dev.dart o lib/main_prod.dart (ver README.md).
void main() => bootstrap(EnvConfig.mock());
