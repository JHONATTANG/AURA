/// Constantes globales de AURA.
class AuraConstants {
  AuraConstants._();

  static const appName = 'AURA';
  static const appVersion = '1.1.0';
  static const buildNumber = '1';

  // Retención local (MCD §3.3)
  static const localTelemetryDays = 30;
  static const localEventDays = 90;

  // Defaults de configuración de subsistemas (MCD §7)
  static const defaultTempMin = 18.0;
  static const defaultTempMax = 28.0;
  static const defaultHumidityMin = 40.0;
  static const defaultHumidityMax = 80.0;
  static const defaultWaterMin = 20.0;
  static const defaultLightHoursOn = 18;
  static const defaultLightStart = '07:00';
}
