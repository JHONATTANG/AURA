import 'app/bootstrap.dart';
import 'core/env/app_env.dart';

/// Entorno PROD — producción.
/// Build:  flutter build appbundle -t lib/main_prod.dart --dart-define-from-file=env/prod.json
void main() => bootstrap(EnvConfig.prod());
