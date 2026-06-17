import '../entities/user.dart';
import '../entities/device.dart';
import '../entities/device_config.dart';
import '../entities/telemetry.dart';
import '../entities/alert.dart';
import '../entities/app_event.dart';

/// Contratos de datos (MCD §2.3). Las implementaciones son mock (sin red) o API
/// (Dio contra el backend NestJS), seleccionadas por entorno en data/providers.

abstract class AuthRepository {
  Future<AuraUser> login(String email, String password);
  Future<AuraUser> register(String name, String email, String password);
  Future<void> forgotPassword(String email);
  Future<void> logout();
  Future<AuraUser?> currentUser();
}

abstract class DeviceRepository {
  Future<List<Device>> getDevices();
  Future<Device> getDevice(String id);

  /// Vinculación por QR (MCD §4.2). Lanza ConflictFailure si ya está vinculado.
  Future<Device> claim(String serial, String claimSecret);
  Future<Device> rename(String id, String name);
  Future<void> unbind(String id);

  Future<DeviceConfig> getConfig(String id);

  /// Persiste config (incrementa version). MCD §3.4.
  Future<DeviceConfig> saveConfig(String id, DeviceConfig config);

  /// Provisioning WiFi por BLE (MCD §4.2). Devuelve true si conectó.
  Future<bool> provisionWifi(String id, String ssid, String password);
}

abstract class TelemetryRepository {
  Future<List<TelemetryPoint>> history(String deviceId, DateTime from, DateTime to);

  /// Stream tiempo real (WebSocket en dev/prod, simulado en mock). MCD §8.5.
  Stream<TelemetryPoint> live(String deviceId);

  Future<List<AppEvent>> events(String deviceId);
}

abstract class AlertRepository {
  Future<List<DeviceAlert>> getAlerts();
  Future<DeviceAlert> resolve(String alertId, {String? note});
}
