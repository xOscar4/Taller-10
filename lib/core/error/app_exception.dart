/// Tipos de error que la app distingue al consultar la API.
enum AppErrorType {
  network,
  timeout,
  rateLimit,
  invalidResponse,
  server,
  unknown,
}

/// Error de la app: lleva un mensaje comprensible para el usuario y el
/// detalle técnico (tipo y código de estado) para los desarrolladores.
class AppException implements Exception {
  final AppErrorType type;
  final int? statusCode;
  final String technicalDetail;

  const AppException({
    required this.type,
    required this.technicalDetail,
    this.statusCode,
  });

  String get userMessage {
    switch (type) {
      case AppErrorType.network:
        return 'Sin conexión a internet. Verifica tu conexión e inténtalo de nuevo.';
      case AppErrorType.timeout:
        return 'El servidor tardó demasiado en responder. Inténtalo de nuevo.';
      case AppErrorType.rateLimit:
        return 'Se alcanzó el límite de consultas. Espera un momento e inténtalo de nuevo.';
      case AppErrorType.invalidResponse:
        return 'No se pudieron interpretar los datos recibidos. Inténtalo más tarde.';
      case AppErrorType.server:
        return 'El servicio de partidos no está disponible en este momento. Inténtalo más tarde.';
      case AppErrorType.unknown:
        return 'Ocurrió un error inesperado. Inténtalo de nuevo.';
    }
  }

  @override
  String toString() =>
      'AppException(type: ${type.name}, statusCode: ${statusCode ?? 'N/A'}, '
      'detail: $technicalDetail)';
}
