import 'enums.dart';

class DeviceAlert {
  final String id;
  final String deviceId;
  final String deviceName;
  final String parameter; // temperature|humidity|water_level|sensor_*
  final AlertStatus status;
  final Severity severity;
  final String message;
  final DateTime openedAt;
  final DateTime? closedAt;
  final String? resolutionNote;

  const DeviceAlert({
    required this.id,
    required this.deviceId,
    required this.deviceName,
    required this.parameter,
    required this.status,
    required this.severity,
    required this.message,
    required this.openedAt,
    this.closedAt,
    this.resolutionNote,
  });

  bool get isActive => status == AlertStatus.active;

  DeviceAlert copyWith({
    AlertStatus? status,
    DateTime? closedAt,
    String? resolutionNote,
  }) {
    return DeviceAlert(
      id: id,
      deviceId: deviceId,
      deviceName: deviceName,
      parameter: parameter,
      status: status ?? this.status,
      severity: severity,
      message: message,
      openedAt: openedAt,
      closedAt: closedAt ?? this.closedAt,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }
}
