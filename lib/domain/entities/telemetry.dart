/// Punto de telemetría (MCD §3.2). Inmutable.
class TelemetryPoint {
  final DateTime time; // UTC
  final double temperature;
  final double humidity;
  final double waterLevel;
  final double ph;
  final double ec;
  final bool pumpOn;
  final bool fanOn;
  final bool lightOn;

  const TelemetryPoint({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.waterLevel,
    required this.ph,
    required this.ec,
    required this.pumpOn,
    required this.fanOn,
    required this.lightOn,
  });

  factory TelemetryPoint.fromJson(Map<String, dynamic> j) => TelemetryPoint(
        time: DateTime.parse(j['time'] as String).toUtc(),
        temperature: (j['temperature'] as num).toDouble(),
        humidity: (j['humidity'] as num).toDouble(),
        waterLevel: (j['water_level'] as num).toDouble(),
        ph: (j['ph'] as num?)?.toDouble() ?? 0,
        ec: (j['ec'] as num?)?.toDouble() ?? 0,
        pumpOn: (j['pump_on'] ?? false) as bool,
        fanOn: (j['fan_on'] ?? false) as bool,
        lightOn: (j['light_on'] ?? false) as bool,
      );

  double metric(TelemetryMetric m) => switch (m) {
        TelemetryMetric.temperature => temperature,
        TelemetryMetric.humidity => humidity,
        TelemetryMetric.waterLevel => waterLevel,
        TelemetryMetric.ph => ph,
        TelemetryMetric.ec => ec,
      };
}

enum TelemetryMetric { temperature, humidity, waterLevel, ph, ec }

extension TelemetryMetricX on TelemetryMetric {
  String get label => switch (this) {
        TelemetryMetric.temperature => 'Temperatura',
        TelemetryMetric.humidity => 'Humedad',
        TelemetryMetric.waterLevel => 'Nivel de agua',
        TelemetryMetric.ph => 'pH',
        TelemetryMetric.ec => 'EC',
      };

  String get unit => switch (this) {
        TelemetryMetric.temperature => '°C',
        TelemetryMetric.humidity => '%',
        TelemetryMetric.waterLevel => '%',
        TelemetryMetric.ph => '',
        TelemetryMetric.ec => 'mS',
      };
}
