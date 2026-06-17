import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../core/env/app_env.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_config.dart';
import '../../domain/entities/telemetry.dart';
import '../../domain/entities/alert.dart';
import '../../domain/entities/app_event.dart';
import '../../domain/entities/enums.dart';
import '../../domain/repositories/repositories.dart';
import 'dio_client.dart';
import 'token_store.dart';

/// Implementaciones reales contra el backend NestJS (MCD §12.3).
/// Activas en entornos dev/prod. Todo error se mapea a Failure por DioClient.

class ApiAuthRepository implements AuthRepository {
  final DioClient _c;
  final TokenStore _tokens;
  ApiAuthRepository(this._c, this._tokens);

  @override
  Future<AuraUser> login(String email, String password) async {
    try {
      final r = await _c.dio.post('/auth/login', data: {'email': email, 'password': password});
      await _tokens.save(access: r.data['accessToken'], refresh: r.data['refreshToken']);
      return AuraUser.fromJson(r.data['user'] as Map<String, dynamic>);
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<AuraUser> register(String name, String email, String password) async {
    try {
      final r = await _c.dio.post('/auth/register',
          data: {'fullName': name, 'email': email, 'password': password});
      return AuraUser.fromJson(r.data['user'] as Map<String, dynamic>);
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    try {
      await _c.dio.post('/auth/forgot', data: {'email': email});
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _c.dio.post('/auth/logout');
    } catch (_) {
      // logout best-effort
    } finally {
      await _tokens.clear();
    }
  }

  @override
  Future<AuraUser?> currentUser() async {
    if (await _tokens.access == null) return null;
    try {
      final r = await _c.dio.get('/me');
      return AuraUser.fromJson(r.data as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

class ApiDeviceRepository implements DeviceRepository {
  final DioClient _c;
  ApiDeviceRepository(this._c);

  @override
  Future<List<Device>> getDevices() async {
    try {
      final r = await _c.dio.get('/devices');
      return (r.data as List).map((e) => Device.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<Device> getDevice(String id) async {
    try {
      final r = await _c.dio.get('/devices/$id');
      return Device.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<Device> claim(String serial, String claimSecret) async {
    try {
      final r = await _c.dio
          .post('/devices/claim', data: {'serial': serial, 'claim_secret': claimSecret});
      return Device.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<Device> rename(String id, String name) async {
    try {
      final r = await _c.dio.patch('/devices/$id', data: {'name': name});
      return Device.fromJson(r.data as Map<String, dynamic>);
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<void> unbind(String id) async {
    try {
      await _c.dio.delete('/devices/$id');
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<DeviceConfig> getConfig(String id) async {
    try {
      final r = await _c.dio.get('/devices/$id/config');
      return DeviceConfig.fromJson((r.data['config'] ?? r.data) as Map<String, dynamic>);
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<DeviceConfig> saveConfig(String id, DeviceConfig config) async {
    try {
      final r = await _c.dio.put('/devices/$id/config', data: {'config': config.toJson()});
      return DeviceConfig.fromJson((r.data['config'] ?? r.data) as Map<String, dynamic>);
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<bool> provisionWifi(String id, String ssid, String password) async {
    // El provisioning real ocurre por BLE (MCD §4.2); aquí se notifica al backend.
    try {
      await _c.dio.post('/devices/$id/wifi', data: {'ssid': ssid});
      return true;
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }
}

class ApiTelemetryRepository implements TelemetryRepository {
  final DioClient _c;
  final TokenStore _tokens;
  ApiTelemetryRepository(this._c, this._tokens);

  @override
  Future<List<TelemetryPoint>> history(String deviceId, DateTime from, DateTime to) async {
    try {
      final r = await _c.dio.get('/devices/$deviceId/telemetry', queryParameters: {
        'from': from.toUtc().toIso8601String(),
        'to': to.toUtc().toIso8601String(),
      });
      return (r.data as List)
          .map((e) => TelemetryPoint.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Stream<TelemetryPoint> live(String deviceId) async* {
    final token = await _tokens.access;
    final uri = Uri.parse('${Env.config.wsBaseUrl}?deviceId=$deviceId&token=$token');
    final channel = WebSocketChannel.connect(uri);
    try {
      await for (final msg in channel.stream) {
        final json = jsonDecode(msg as String) as Map<String, dynamic>;
        if (json['type'] == 'telemetry') {
          yield TelemetryPoint.fromJson(json['data'] as Map<String, dynamic>);
        }
      }
    } finally {
      await channel.sink.close();
    }
  }

  @override
  Future<List<AppEvent>> events(String deviceId) async {
    try {
      final r = await _c.dio.get('/devices/$deviceId/events');
      return (r.data as List).map((e) {
        final m = e as Map<String, dynamic>;
        return AppEvent(
          id: m['id'].toString(),
          deviceId: deviceId,
          time: DateTime.parse(m['time'] as String),
          type: m['type'] as String,
          severity: Severity.values.firstWhere(
              (s) => s.name == (m['severity'] ?? 'info'),
              orElse: () => Severity.info),
          message: m['message'] as String,
        );
      }).toList();
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }
}

class ApiAlertRepository implements AlertRepository {
  final DioClient _c;
  ApiAlertRepository(this._c);

  @override
  Future<List<DeviceAlert>> getAlerts() async {
    try {
      final r = await _c.dio.get('/alerts');
      return (r.data as List).map((e) {
        final m = e as Map<String, dynamic>;
        return DeviceAlert(
          id: m['id'].toString(),
          deviceId: m['device_id'].toString(),
          deviceName: (m['device_name'] ?? 'Incubadora') as String,
          parameter: m['parameter'] as String,
          status: AlertStatus.values.firstWhere(
              (s) => s.name == _statusName(m['status'] as String),
              orElse: () => AlertStatus.active),
          severity: Severity.values.firstWhere(
              (s) => s.name == (m['severity'] ?? 'warning'),
              orElse: () => Severity.warning),
          message: m['message'] as String,
          openedAt: DateTime.parse(m['opened_at'] as String),
          closedAt: m['closed_at'] != null ? DateTime.tryParse(m['closed_at'] as String) : null,
        );
      }).toList();
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  @override
  Future<DeviceAlert> resolve(String alertId, {String? note}) async {
    try {
      final r = await _c.dio.patch('/alerts/$alertId/resolve', data: {'note': note});
      final m = r.data as Map<String, dynamic>;
      return DeviceAlert(
        id: m['id'].toString(),
        deviceId: m['device_id'].toString(),
        deviceName: (m['device_name'] ?? 'Incubadora') as String,
        parameter: m['parameter'] as String,
        status: AlertStatus.resolved,
        severity: Severity.info,
        message: m['message'] as String,
        openedAt: DateTime.parse(m['opened_at'] as String),
        closedAt: DateTime.now(),
        resolutionNote: note,
      );
    } catch (e) {
      DioClient.rethrowAsFailure(e);
    }
  }

  String _statusName(String s) => switch (s) {
        'auto_resolved' => 'autoResolved',
        _ => s,
      };
}
