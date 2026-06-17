import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';

import '../../core/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_config.dart';
import '../../domain/entities/telemetry.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/app_event.dart';
import '../../domain/entities/enums.dart';
import '../../domain/repositories/repositories.dart';
import 'demo_seed.dart';

/// Estado mutable en memoria, compartido por los repos mock (singleton).
class MockStore {
  MockStore._() {
    devices = DemoSeed.devices();
    configs = DemoSeed.configs();
    telemetry = DemoSeed.telemetry();
    alerts = DemoSeed.alerts();
    events = DemoSeed.events();
  }
  static final MockStore instance = MockStore._();

  AuraUser? user;
  late List<Device> devices;
  late Map<String, DeviceConfig> configs;
  late Map<String, List<TelemetryPoint>> telemetry;
  late List<DeviceAlert> alerts;
  late Map<String, List<AppEvent>> events;
}

const _latency = Duration(milliseconds: 450);

class MockAuthRepository implements AuthRepository {
  final MockStore _s = MockStore.instance;

  @override
  Future<AuraUser> login(String email, String password) async {
    await Future.delayed(_latency);
    if (password.length < 4) {
      throw FailureException(const UnauthorizedFailure('Credenciales incorrectas.'));
    }
    _s.user = DemoSeed.user;
    return _s.user!;
  }

  @override
  Future<AuraUser> register(String name, String email, String password) async {
    await Future.delayed(_latency);
    if (email == DemoSeed.user.email) {
      throw FailureException(
          const ConflictFailure('Este correo ya está registrado. ¿Olvidaste tu contraseña?'));
    }
    _s.user = AuraUser(id: 'u-new', email: email, fullName: name);
    return _s.user!;
  }

  @override
  Future<void> forgotPassword(String email) async => Future.delayed(_latency);

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 150));
    _s.user = null;
  }

  @override
  Future<AuraUser?> currentUser() async => _s.user;
}

class MockDeviceRepository implements DeviceRepository {
  final MockStore _s = MockStore.instance;

  @override
  Future<List<Device>> getDevices() async {
    await Future.delayed(_latency);
    return List.unmodifiable(_s.devices);
  }

  @override
  Future<Device> getDevice(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final d = _s.devices.where((e) => e.id == id).firstOrNull;
    if (d == null) throw FailureException(const NotFoundFailure());
    return d;
  }

  @override
  Future<Device> claim(String serial, String claimSecret) async {
    await Future.delayed(_latency);
    final existing = _s.devices.where((e) => e.serial == serial).firstOrNull;
    if (existing != null) {
      throw FailureException(const ConflictFailure(
          'Este dispositivo ya está vinculado a otra cuenta. Contacta a soporte para transferir la propiedad.'));
    }
    final id = 'NEW-${Random().nextInt(9000) + 1000}';
    final dev = Device(
      id: id,
      serial: serial,
      name: 'Nueva incubadora',
      connectivity: ConnectivityState.offline,
      plantCount: 0,
    );
    _s.devices = [..._s.devices, dev];
    _s.configs[id] = const DeviceConfig();
    _s.telemetry[id] = [];
    _s.events[id] = [];
    return dev;
  }

  @override
  Future<Device> rename(String id, String name) async {
    await Future.delayed(const Duration(milliseconds: 250));
    _s.devices = _s.devices.map((d) => d.id == id ? d.copyWith(name: name) : d).toList();
    return getDevice(id);
  }

  @override
  Future<void> unbind(String id) async {
    await Future.delayed(_latency);
    _s.devices = _s.devices.where((d) => d.id != id).toList();
  }

  @override
  Future<DeviceConfig> getConfig(String id) async {
    await Future.delayed(const Duration(milliseconds: 250));
    return _s.configs[id] ?? const DeviceConfig();
  }

  @override
  Future<DeviceConfig> saveConfig(String id, DeviceConfig config) async {
    await Future.delayed(_latency);
    final next = config.copyWith(version: (config.version) + 1);
    _s.configs[id] = next;
    return next;
  }

  @override
  Future<bool> provisionWifi(String id, String ssid, String password) async {
    await Future.delayed(const Duration(seconds: 2));
    if (password.isEmpty) {
      throw FailureException(
          const ValidationFailure('No se pudo conectar. Verifica la contraseña.'));
    }
    _s.devices = _s.devices
        .map((d) => d.id == id
            ? d.copyWith(wifiSsid: ssid, connectivity: ConnectivityState.online)
            : d)
        .toList();
    return true;
  }
}

class MockTelemetryRepository implements TelemetryRepository {
  final MockStore _s = MockStore.instance;

  @override
  Future<List<TelemetryPoint>> history(String deviceId, DateTime from, DateTime to) async {
    await Future.delayed(_latency);
    final all = _s.telemetry[deviceId] ?? [];
    return all.where((p) => p.time.isAfter(from) && p.time.isBefore(to)).toList();
  }

  @override
  Stream<TelemetryPoint> live(String deviceId) async* {
    final base = _s.telemetry[deviceId]?.lastOrNull;
    final rnd = Random();
    var temp = base?.temperature ?? 24;
    var hum = base?.humidity ?? 65;
    while (true) {
      await Future.delayed(const Duration(seconds: 3));
      temp += rnd.nextDouble() * 0.6 - 0.3;
      hum += rnd.nextDouble() * 1.0 - 0.5;
      yield TelemetryPoint(
        time: DateTime.now().toUtc(),
        temperature: double.parse(temp.toStringAsFixed(1)),
        humidity: double.parse(hum.toStringAsFixed(1)),
        waterLevel: base?.waterLevel ?? 80,
        ph: base?.ph ?? 6.8,
        ec: base?.ec ?? 1.8,
        pumpOn: false,
        fanOn: temp > 28,
        lightOn: DateTime.now().hour >= 7 && DateTime.now().hour < 23,
      );
    }
  }

  @override
  Future<List<AppEvent>> events(String deviceId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final list = [...(_s.events[deviceId] ?? <AppEvent>[])]
      ..sort((a, b) => b.time.compareTo(a.time));
    return list;
  }
}

class MockAlertRepository implements AlertRepository {
  final MockStore _s = MockStore.instance;

  @override
  Future<List<DeviceAlert>> getAlerts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final list = [..._s.alerts]..sort((a, b) => b.openedAt.compareTo(a.openedAt));
    return list;
  }

  @override
  Future<DeviceAlert> resolve(String alertId, {String? note}) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _s.alerts = _s.alerts.map((a) {
      if (a.id != alertId) return a;
      return a.copyWith(
        status: AlertStatus.resolved,
        closedAt: DateTime.now(),
        resolutionNote: note,
      );
    }).toList();
    return _s.alerts.firstWhere((a) => a.id == alertId);
  }
}
