/// Manejo de errores tipado (MCD §12.4): ningún error HTTP llega crudo a la UI.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sin conexión. Reintenta.']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Tu sesión expiró. Inicia sesión de nuevo.']);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'No tienes acceso a este recurso.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'No encontramos lo que buscabas.']);
}

class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

class ValidationFailure extends Failure {
  final String? field;
  const ValidationFailure(super.message, {this.field});
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Algo salió mal en el servidor. Reintenta.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Ocurrió un error inesperado.']);
}

/// Excepción transportadora para flujos async (los repos lanzan; la UI captura
/// vía AsyncValue.error y muestra ErrorState).
class FailureException implements Exception {
  final Failure failure;
  FailureException(this.failure);
  @override
  String toString() => failure.message;
}
