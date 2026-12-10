import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'app_exception.dart';

/// Convierte cualquier error en un [AppException] y registra el detalle
/// técnico (tipo de error y código de estado, si existe) en consola.
class ErrorHandler {
  ErrorHandler._();

  static AppException handle(Object error, [StackTrace? stackTrace]) {
    final AppException exception = _map(error);
    _log(exception, error, stackTrace);
    return exception;
  }

  static AppException _map(Object error) {
    if (error is AppException) return error;

    if (error is DioException) {
      final int? status = error.response?.statusCode;
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          return AppException(
            type: AppErrorType.timeout,
            statusCode: status,
            technicalDetail: 'DioExceptionType.${error.type.name}: ${error.message}',
          );
        case DioExceptionType.connectionError:
          return AppException(
            type: AppErrorType.network,
            statusCode: status,
            technicalDetail: 'DioExceptionType.connectionError: ${error.message}',
          );
        case DioExceptionType.badResponse:
          if (status == 429) {
            return AppException(
              type: AppErrorType.rateLimit,
              statusCode: status,
              technicalDetail: 'HTTP 429 Too Many Requests. '
                  'Reinicio del contador en: '
                  '${error.response?.headers.value('X-RequestCounter-Reset') ?? '?'} s. '
                  'Respuesta: ${error.response?.data}',
            );
          }
          return AppException(
            type: AppErrorType.server,
            statusCode: status,
            technicalDetail: 'HTTP $status. Respuesta: ${error.response?.data}',
          );
        case DioExceptionType.unknown:
          if (error.error is SocketException) {
            return AppException(
              type: AppErrorType.network,
              statusCode: status,
              technicalDetail: 'SocketException: ${error.error}',
            );
          }
          if (error.error is FormatException) {
            return AppException(
              type: AppErrorType.invalidResponse,
              statusCode: status,
              technicalDetail: 'FormatException: ${error.error}',
            );
          }
          return AppException(
            type: AppErrorType.unknown,
            statusCode: status,
            technicalDetail: 'DioExceptionType.unknown: ${error.error ?? error.message}',
          );
        case DioExceptionType.badCertificate:
        case DioExceptionType.cancel:
          return AppException(
            type: AppErrorType.unknown,
            statusCode: status,
            technicalDetail: 'DioExceptionType.${error.type.name}: ${error.message}',
          );
      }
    }

    if (error is SocketException) {
      return AppException(
        type: AppErrorType.network,
        technicalDetail: 'SocketException: $error',
      );
    }

    // JSON con estructura inesperada o campos con tipo incorrecto.
    if (error is FormatException || error is TypeError) {
      return AppException(
        type: AppErrorType.invalidResponse,
        technicalDetail: '${error.runtimeType}: $error',
      );
    }

    return AppException(
      type: AppErrorType.unknown,
      technicalDetail: '${error.runtimeType}: $error',
    );
  }

  static void _log(AppException exception, Object original, StackTrace? st) {
    debugPrint('════════ [API ERROR] ════════');
    debugPrint('Tipo de error : ${exception.type.name}');
    debugPrint('Código estado : ${exception.statusCode ?? 'N/A'}');
    debugPrint('Detalle       : ${exception.technicalDetail}');
    debugPrint('Excepción     : ${original.runtimeType}');
    if (st != null) debugPrint('StackTrace    :\n$st');
    debugPrint('═════════════════════════════');
  }
}
