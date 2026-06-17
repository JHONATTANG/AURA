import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_config.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/app_event.dart';
import '../../domain/entities/telemetry.dart';

final devicesProvider = FutureProvider<List<Device>>((ref) {
  return ref.watch(deviceRepositoryProvider).getDevices();
});

final deviceProvider = FutureProvider.family<Device, String>((ref, id) {
  return ref.watch(deviceRepositoryProvider).getDevice(id);
});

final deviceConfigProvider = FutureProvider.family<DeviceConfig, String>((ref, id) {
  return ref.watch(deviceRepositoryProvider).getConfig(id);
});

final alertsProvider = FutureProvider<List<DeviceAlert>>((ref) {
  return ref.watch(alertRepositoryProvider).getAlerts();
});

final activeAlertsCountProvider = FutureProvider<int>((ref) async {
  final alerts = await ref.watch(alertsProvider.future);
  return alerts.where((a) => a.isActive).length;
});

final deviceEventsProvider = FutureProvider.family<List<AppEvent>, String>((ref, id) {
  return ref.watch(telemetryRepositoryProvider).events(id);
});

/// Telemetría en vivo (stream). MCD §8.5.
final liveTelemetryProvider =
    StreamProvider.family<TelemetryPoint, String>((ref, id) {
  return ref.watch(telemetryRepositoryProvider).live(id);
});

/// Historial por rango (días hacia atrás).
final historyProvider =
    FutureProvider.family<List<TelemetryPoint>, ({String id, int days})>((ref, args) {
  final now = DateTime.now();
  return ref.watch(telemetryRepositoryProvider).history(
        args.id,
        now.subtract(Duration(days: args.days)),
        now,
      );
});
