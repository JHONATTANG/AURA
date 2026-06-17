import 'enums.dart';
import 'telemetry.dart';

class Device {
  final String id;
  final String serial;
  final String name;
  final String model;
  final String firmwareVersion;
  final ConnectivityState connectivity;
  final DeviceHealth health;
  final int plantCount;
  final String? wifiSsid;
  final DateTime? lastSeenAt;
  final TelemetryPoint? lastTelemetry;

  const Device({
    required this.id,
    required this.serial,
    required this.name,
    this.model = 'AURA-M',
    this.firmwareVersion = 'v3.2.1',
    this.connectivity = ConnectivityState.offline,
    this.health = DeviceHealth.optimal,
    this.plantCount = 0,
    this.wifiSsid,
    this.lastSeenAt,
    this.lastTelemetry,
  });

  bool get isOnline => connectivity == ConnectivityState.online;

  Device copyWith({
    String? name,
    ConnectivityState? connectivity,
    DeviceHealth? health,
    String? wifiSsid,
    DateTime? lastSeenAt,
    TelemetryPoint? lastTelemetry,
  }) {
    return Device(
      id: id,
      serial: serial,
      name: name ?? this.name,
      model: model,
      firmwareVersion: firmwareVersion,
      connectivity: connectivity ?? this.connectivity,
      health: health ?? this.health,
      plantCount: plantCount,
      wifiSsid: wifiSsid ?? this.wifiSsid,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      lastTelemetry: lastTelemetry ?? this.lastTelemetry,
    );
  }

  factory Device.fromJson(Map<String, dynamic> j) => Device(
        id: j['id'] as String,
        serial: (j['serial'] ?? '') as String,
        name: (j['name'] ?? 'Incubadora') as String,
        model: (j['model'] ?? 'AURA-M') as String,
        firmwareVersion: (j['firmware_ver'] ?? 'v3.2.1') as String,
        connectivity: (j['online'] == true)
            ? ConnectivityState.online
            : ConnectivityState.offline,
        wifiSsid: j['wifi_ssid'] as String?,
        lastSeenAt: j['last_seen_at'] != null
            ? DateTime.tryParse(j['last_seen_at'] as String)
            : null,
        lastTelemetry: j['last_telemetry'] != null
            ? TelemetryPoint.fromJson(j['last_telemetry'] as Map<String, dynamic>)
            : null,
      );
}
