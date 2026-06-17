import '../../core/constants.dart';

/// Configuración de subsistemas (MCD §7). Versionada para resolución de
/// conflictos (mayor `version` gana, MCD §3.4).
class DeviceConfig {
  final double tempMin;
  final double tempMax;
  final double humidityMin;
  final double humidityMax;
  final double waterMin;

  // Iluminación
  final String lightStart; // HH:mm
  final int lightHoursOn;
  final int lightIntensity; // 0-100
  final String lightSpectrum; // full|veg|bloom
  final bool lightManualOn;
  final bool lightAuto;

  // Ventilación
  final int fanSpeed; // 0-100
  final bool fanManualOn;
  final bool fanAuto;

  // Frecuencias sonoras
  final bool soundEnabled;
  final int soundFrequencyHz;
  final int soundIntensity;
  final bool soundManualOn;

  final int version;

  const DeviceConfig({
    this.tempMin = AuraConstants.defaultTempMin,
    this.tempMax = AuraConstants.defaultTempMax,
    this.humidityMin = AuraConstants.defaultHumidityMin,
    this.humidityMax = AuraConstants.defaultHumidityMax,
    this.waterMin = AuraConstants.defaultWaterMin,
    this.lightStart = AuraConstants.defaultLightStart,
    this.lightHoursOn = AuraConstants.defaultLightHoursOn,
    this.lightIntensity = 80,
    this.lightSpectrum = 'full',
    this.lightManualOn = false,
    this.lightAuto = true,
    this.fanSpeed = 60,
    this.fanManualOn = false,
    this.fanAuto = true,
    this.soundEnabled = false,
    this.soundFrequencyHz = 1000,
    this.soundIntensity = 40,
    this.soundManualOn = false,
    this.version = 1,
  });

  int get lightHoursOff => 24 - lightHoursOn;

  DeviceConfig copyWith({
    double? tempMin,
    double? tempMax,
    double? humidityMin,
    double? humidityMax,
    double? waterMin,
    String? lightStart,
    int? lightHoursOn,
    int? lightIntensity,
    String? lightSpectrum,
    bool? lightManualOn,
    bool? lightAuto,
    int? fanSpeed,
    bool? fanManualOn,
    bool? fanAuto,
    bool? soundEnabled,
    int? soundFrequencyHz,
    int? soundIntensity,
    bool? soundManualOn,
    int? version,
  }) {
    return DeviceConfig(
      tempMin: tempMin ?? this.tempMin,
      tempMax: tempMax ?? this.tempMax,
      humidityMin: humidityMin ?? this.humidityMin,
      humidityMax: humidityMax ?? this.humidityMax,
      waterMin: waterMin ?? this.waterMin,
      lightStart: lightStart ?? this.lightStart,
      lightHoursOn: lightHoursOn ?? this.lightHoursOn,
      lightIntensity: lightIntensity ?? this.lightIntensity,
      lightSpectrum: lightSpectrum ?? this.lightSpectrum,
      lightManualOn: lightManualOn ?? this.lightManualOn,
      lightAuto: lightAuto ?? this.lightAuto,
      fanSpeed: fanSpeed ?? this.fanSpeed,
      fanManualOn: fanManualOn ?? this.fanManualOn,
      fanAuto: fanAuto ?? this.fanAuto,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      soundFrequencyHz: soundFrequencyHz ?? this.soundFrequencyHz,
      soundIntensity: soundIntensity ?? this.soundIntensity,
      soundManualOn: soundManualOn ?? this.soundManualOn,
      version: version ?? this.version,
    );
  }

  factory DeviceConfig.fromJson(Map<String, dynamic> j) => DeviceConfig(
        tempMin: (j['tempMin'] as num?)?.toDouble() ?? AuraConstants.defaultTempMin,
        tempMax: (j['tempMax'] as num?)?.toDouble() ?? AuraConstants.defaultTempMax,
        humidityMin: (j['humidityMin'] as num?)?.toDouble() ?? AuraConstants.defaultHumidityMin,
        humidityMax: (j['humidityMax'] as num?)?.toDouble() ?? AuraConstants.defaultHumidityMax,
        waterMin: (j['waterMin'] as num?)?.toDouble() ?? AuraConstants.defaultWaterMin,
        lightStart: (j['lightStart'] ?? AuraConstants.defaultLightStart) as String,
        lightHoursOn: (j['lightHoursOn'] as num?)?.toInt() ?? AuraConstants.defaultLightHoursOn,
        lightIntensity: (j['lightIntensity'] as num?)?.toInt() ?? 80,
        lightSpectrum: (j['lightSpectrum'] ?? 'full') as String,
        lightManualOn: (j['lightManualOn'] ?? false) as bool,
        lightAuto: (j['lightAuto'] ?? true) as bool,
        fanSpeed: (j['fanSpeed'] as num?)?.toInt() ?? 60,
        fanManualOn: (j['fanManualOn'] ?? false) as bool,
        fanAuto: (j['fanAuto'] ?? true) as bool,
        soundEnabled: (j['soundEnabled'] ?? false) as bool,
        soundFrequencyHz: (j['soundFrequencyHz'] as num?)?.toInt() ?? 1000,
        soundIntensity: (j['soundIntensity'] as num?)?.toInt() ?? 40,
        soundManualOn: (j['soundManualOn'] ?? false) as bool,
        version: (j['version'] as num?)?.toInt() ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'tempMin': tempMin,
        'tempMax': tempMax,
        'humidityMin': humidityMin,
        'humidityMax': humidityMax,
        'waterMin': waterMin,
        'lightStart': lightStart,
        'lightHoursOn': lightHoursOn,
        'lightIntensity': lightIntensity,
        'lightSpectrum': lightSpectrum,
        'lightManualOn': lightManualOn,
        'lightAuto': lightAuto,
        'fanSpeed': fanSpeed,
        'fanManualOn': fanManualOn,
        'fanAuto': fanAuto,
        'soundEnabled': soundEnabled,
        'soundFrequencyHz': soundFrequencyHz,
        'soundIntensity': soundIntensity,
        'soundManualOn': soundManualOn,
        'version': version,
      };
}
