import 'enums.dart';

/// Evento del log de la incubadora (MCD §13, US-013).
class AppEvent {
  final String id;
  final String deviceId;
  final DateTime time;
  final String type; // PUMP_ON, FAN_ON, LIGHT_ON, ERROR_SENSOR_*, WIFI_*, BOOT...
  final Severity severity;
  final String message;

  const AppEvent({
    required this.id,
    required this.deviceId,
    required this.time,
    required this.type,
    required this.severity,
    required this.message,
  });
}
