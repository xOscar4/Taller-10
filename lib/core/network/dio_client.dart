import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';

/// Cliente HTTP centralizado: baseUrl, header de autenticación y timeouts
/// se configuran en un único lugar para toda la app.
class DioClient {
  DioClient._();

  static Dio create() {
    if (ApiConfig.apiKey.isEmpty) {
      debugPrint(
        '[DioClient] ADVERTENCIA: FOOTBALL_API_KEY está vacía. '
        'Ejecuta con --dart-define=FOOTBALL_API_KEY=tu_key',
      );
    }

    return Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        responseType: ResponseType.json,
        headers: {
          ApiConfig.authHeader: ApiConfig.apiKey,
          'Accept': 'application/json',
        },
      ),
    );
  }
}
