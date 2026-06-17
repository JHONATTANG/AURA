import 'package:dio/dio.dart';

import '../../core/env/app_env.dart';
import '../../core/result.dart';
import 'token_store.dart';

/// Cliente HTTP central (MCD §12). Adjunta JWT y mapea TODO error a [Failure]
/// (regla §12.4: ningún 400/404 llega crudo a la UI).
class DioClient {
  final Dio dio;
  final TokenStore tokenStore;

  DioClient(this.tokenStore)
      : dio = Dio(BaseOptions(
          baseUrl: Env.config.apiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Content-Type': 'application/json'},
        )) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStore.access;
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (e, handler) => handler.reject(
        DioException(
          requestOptions: e.requestOptions,
          error: mapError(e),
          type: e.type,
          response: e.response,
        ),
      ),
    ));
  }

  static Failure mapError(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const NetworkFailure();
    }
    final code = e.response?.statusCode ?? 0;
    final data = e.response?.data;
    final msg = (data is Map && data['message'] != null) ? data['message'].toString() : null;
    final field = (data is Map && data['details'] is Map) ? data['details']['field']?.toString() : null;
    return switch (code) {
      400 => ValidationFailure(msg ?? 'Datos inválidos.', field: field),
      401 => const UnauthorizedFailure(),
      403 => const ForbiddenFailure(),
      404 => NotFoundFailure(msg ?? 'No encontramos lo que buscabas.'),
      409 => ConflictFailure(msg ?? 'Conflicto con un recurso existente.'),
      429 => const ServerFailure('Demasiadas solicitudes. Intenta en un momento.'),
      >= 500 => const ServerFailure(),
      _ => UnknownFailure(msg ?? 'Ocurrió un error inesperado.'),
    };
  }

  /// Convierte una DioException ya mapeada en FailureException para la UI.
  static Never rethrowAsFailure(Object e) {
    if (e is DioException && e.error is Failure) {
      throw FailureException(e.error as Failure);
    }
    if (e is FailureException) throw e;
    throw FailureException(const UnknownFailure());
  }
}
