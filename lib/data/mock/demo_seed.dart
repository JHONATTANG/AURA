import 'dart:math';

import '../../core/constants.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_config.dart';
import '../../domain/entities/telemetry.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/app_event.dart';
import '../../domain/entities/enums.dart';

/// Datos de demostración (MCD §arranque, regla #6: la app nunca arranca vacía).
class DemoSeed {
  static const AuraUser user = AuraUser(
    id: 'u-demo',
    email: 'demo@aura.app',
    fullName: 'Usuario Demo',
    role: 'owner',
    emailVerified: true,
  );

  static List<Device> devices() {
    final now = DateTime.now();
    return [
      Device(
        id: 'A01',
        serial: 'AURA-A01-2026-0001',
        name: 'Jardín Norte',
        connectivity: ConnectivityState.online,
        health: DeviceHealth.optimal,
        plantCount: 12,
        wifiSsid: 'CasaNoxum',
        lastSeenAt: now,
        lastTelemetry: _point(now, 24.3, 66, 84, 6.9, 1.8),
      ),
      Device(
        id: 'A02',
        serial: 'AURA-A02-2026-0002',
        name: 'Invernadero Sur',
        connectivity: ConnectivityState.online,
        health: DeviceHealth.warning,
        plantCount: 8,
        wifiSsid: 'CasaNoxum',
        lastSeenAt: now,
        lastTelemetry: _point(now, 29.6, 71, 18, 7.4, 2.1),
      ),
      Device(
        id: 'B01',
        serial: 'AURA-B01-2026-0003',
        name: 'Laboratorio',
        connectivity: ConnectivityState.ble,
        health: DeviceHealth.optimal,
        plantCount: 4,
        wifiSsid: null,
        lastSeenAt: now.subtract(const Duration(minutes: 12)),
        lastTelemetry: _point(now, 22.1, 58, 73, 6.5, 1.6),
      ),
    ];
  }

  static Map<String, DeviceConfig> configs() => {
        'A01': const DeviceConfig(),
        'A02': const DeviceConfig(tempMax: 28, soundEnabled: true),
        'B01': const DeviceConfig(lightHoursOn: 16),
      };

  /// 30 días de telemetría horaria por dispositivo (MCD §3.3).
  static Map<String, List<TelemetryPoint>> telemetry() {
    final out = <String, List<TelemetryPoint>>{};
    final now = DateTime.now();
    for (final d in devices()) {
      final rnd = Random(d.id.hashCode);
      final pts = <TelemetryPoint>[];
      final start = now.subtract(const Duration(days: AuraConstants.localTelemetryDays));
      for (var t = start;
          t.isBefore(now);
          t = t.add(const Duration(hours: 1))) {
        final hour = t.hour;
        // Ciclo diario: más cálido de día.
        final dayWarmth = sin((hour / 24) * 2 * pi) * 2.2;
        final temp = 24 + dayWarmth + (rnd.nextDouble() * 1.4 - 0.7);
        final hum = 64 + sin((hour / 24) * 2 * pi + 1) * 6 + (rnd.nextDouble() * 4 - 2);
        final water = (95 - (t.difference(start).inHours % 120) * 0.25)
            .clamp(15, 100)
            .toDouble();
        final ph = 6.8 + (rnd.nextDouble() * 0.6 - 0.3);
        final ec = 1.8 + (rnd.nextDouble() * 0.3 - 0.15);
        pts.add(_point(t, temp, hum, water, ph, ec, lightOn: hour >= 7 && hour < 23));
      }
      out[d.id] = pts;
    }
    return out;
  }

  static List<DeviceAlert> alerts() {
    final now = DateTime.now();
    return [
      DeviceAlert(
        id: 'al-1',
        deviceId: 'A02',
        deviceName: 'Invernadero Sur',
        parameter: 'temperature',
        status: AlertStatus.active,
        severity: Severity.warning,
        message: 'Temperatura alta (29.6°C). Umbral máximo: 28°C.',
        openedAt: now.subtract(const Duration(minutes: 22)),
      ),
      DeviceAlert(
        id: 'al-2',
        deviceId: 'A02',
        deviceName: 'Invernadero Sur',
        parameter: 'water_level',
        status: AlertStatus.active,
        severity: Severity.error,
        message: 'Nivel de agua bajo (18%). Rellena el depósito.',
        openedAt: now.subtract(const Duration(hours: 1, minutes: 5)),
      ),
      DeviceAlert(
        id: 'al-3',
        deviceId: 'A01',
        deviceName: 'Jardín Norte',
        parameter: 'humidity',
        status: AlertStatus.autoResolved,
        severity: Severity.info,
        message: 'Humedad normalizada (66%).',
        openedAt: now.subtract(const Duration(hours: 6)),
        closedAt: now.subtract(const Duration(hours: 5, minutes: 40)),
      ),
    ];
  }

  static Map<String, List<AppEvent>> events() {
    final now = DateTime.now();
    List<AppEvent> forDevice(String id) => [
          AppEvent(id: '$id-e1', deviceId: id, time: now.subtract(const Duration(minutes: 8)), type: 'FAN_ON', severity: Severity.info, message: 'Ventilador activado (temperatura alta).'),
          AppEvent(id: '$id-e2', deviceId: id, time: now.subtract(const Duration(hours: 1)), type: 'LIGHT_ON', severity: Severity.info, message: 'Ciclo de iluminación iniciado (07:00).'),
          AppEvent(id: '$id-e3', deviceId: id, time: now.subtract(const Duration(hours: 3)), type: 'PUMP_ON', severity: Severity.info, message: 'Bomba de riego activada 5 min (humedad baja).'),
          AppEvent(id: '$id-e4', deviceId: id, time: now.subtract(const Duration(hours: 9)), type: 'WIFI_CONNECTED', severity: Severity.info, message: 'WiFi conectado: CasaNoxum.'),
          AppEvent(id: '$id-e5', deviceId: id, time: now.subtract(const Duration(days: 1)), type: 'BOOT', severity: Severity.info, message: 'Dispositivo reiniciado y operativo.'),
        ];
    return {for (final d in devices()) d.id: forDevice(d.id)};
  }

  static TelemetryPoint _point(
    DateTime t,
    double temp,
    double hum,
    double water,
    double ph,
    double ec, {
    bool lightOn = true,
  }) =>
      TelemetryPoint(
        time: t,
        temperature: double.parse(temp.toStringAsFixed(1)),
        humidity: double.parse(hum.toStringAsFixed(1)),
        waterLevel: double.parse(water.toStringAsFixed(1)),
        ph: double.parse(ph.toStringAsFixed(2)),
        ec: double.parse(ec.toStringAsFixed(2)),
        pumpOn: false,
        fanOn: temp > 28,
        lightOn: lightOn,
      );
}
