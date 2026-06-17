/// Sistema de entornos (MCD §2, README.md).
///
/// Tres entornos seleccionables por entrypoint:
///  • [AppEnv.mock] → datos simulados, sin conexiones de red. Para `flutter run`
///    inmediato y visualización de la app sin credenciales.
///  • [AppEnv.dev]  → backend de desarrollo real (requiere credenciales).
///  • [AppEnv.prod] → producción.
enum AppEnv { mock, dev, prod }

class EnvConfig {
  final AppEnv env;

  /// Base REST, p. ej. https://api.dev.aura.noxum.io/api/v1
  final String apiBaseUrl;

  /// Base WebSocket realtime, p. ej. wss://api.dev.aura.noxum.io/realtime
  final String wsBaseUrl;

  const EnvConfig({
    required this.env,
    required this.apiBaseUrl,
    required this.wsBaseUrl,
  });

  /// Cuando es true la app usa repositorios mock (sin red).
  bool get useMocks => env == AppEnv.mock;

  String get label => switch (env) {
        AppEnv.mock => 'MOCK',
        AppEnv.dev => 'DEV',
        AppEnv.prod => 'PROD',
      };

  /// Muestra el banner de entorno salvo en producción.
  bool get showEnvBanner => env != AppEnv.prod;

  // ---- Fábricas por entorno -------------------------------------------------

  factory EnvConfig.mock() => const EnvConfig(
        env: AppEnv.mock,
        apiBaseUrl: 'http://localhost:3000/api/v1',
        wsBaseUrl: 'ws://localhost:3000/realtime',
      );

  /// Valores tomados de --dart-define (ver README.md). Tienen un default local.
  factory EnvConfig.dev() => const EnvConfig(
        env: AppEnv.dev,
        apiBaseUrl: String.fromEnvironment(
          'AURA_API_BASE_URL',
          defaultValue: 'http://10.0.2.2:3000/api/v1',
        ),
        wsBaseUrl: String.fromEnvironment(
          'AURA_WS_BASE_URL',
          defaultValue: 'ws://10.0.2.2:3000/realtime',
        ),
      );

  factory EnvConfig.prod() => const EnvConfig(
        env: AppEnv.prod,
        apiBaseUrl: String.fromEnvironment(
          'AURA_API_BASE_URL',
          defaultValue: 'https://api.aura.noxum.io/api/v1',
        ),
        wsBaseUrl: String.fromEnvironment(
          'AURA_WS_BASE_URL',
          defaultValue: 'wss://api.aura.noxum.io/realtime',
        ),
      );
}

/// Holder global, fijado una sola vez en bootstrap() antes de runApp.
class Env {
  Env._();
  static late EnvConfig config;
}
