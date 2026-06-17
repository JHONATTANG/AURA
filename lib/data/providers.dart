import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/env/app_env.dart';
import '../domain/repositories/repositories.dart';
import 'mock/mock_repositories.dart';
import 'remote/api_repositories.dart';
import 'remote/dio_client.dart';
import 'remote/token_store.dart';

/// Selección de implementación por entorno (MCD §2.2, README.md):
///  • Env.config.useMocks == true  → repos mock (sin red).
///  • false (dev/prod)             → repos API (Dio contra NestJS).

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient(ref.read(tokenStoreProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (Env.config.useMocks) return MockAuthRepository();
  return ApiAuthRepository(ref.read(dioClientProvider), ref.read(tokenStoreProvider));
});

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  if (Env.config.useMocks) return MockDeviceRepository();
  return ApiDeviceRepository(ref.read(dioClientProvider));
});

final telemetryRepositoryProvider = Provider<TelemetryRepository>((ref) {
  if (Env.config.useMocks) return MockTelemetryRepository();
  return ApiTelemetryRepository(ref.read(dioClientProvider), ref.read(tokenStoreProvider));
});

final alertRepositoryProvider = Provider<AlertRepository>((ref) {
  if (Env.config.useMocks) return MockAlertRepository();
  return ApiAlertRepository(ref.read(dioClientProvider));
});
