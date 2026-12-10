/// Configuración central de la API de football-data.org.
///
/// La API key NO se escribe en el código: se pasa al ejecutar la app con
///   flutter run --dart-define=FOOTBALL_API_KEY=tu_key
/// o al generar la APK con
///   flutter build apk --release --dart-define=FOOTBALL_API_KEY=tu_key
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'https://api.football-data.org/v4';

  /// Header en el que football-data.org espera la key.
  static const String authHeader = 'X-Auth-Token';

  static const String apiKey = String.fromEnvironment('FOOTBALL_API_KEY');

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 10);
}
