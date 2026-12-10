import '../entities/match.dart';

/// Contrato del repositorio de partidos (capa de dominio).
/// La implementación concreta vive en la capa de datos.
abstract class MatchesRepository {
  /// Devuelve los partidos entre [dateFrom] y [dateTo] (fechas en UTC).
  /// Lanza [AppException] si la consulta falla.
  Future<List<Match>> getMatches({
    required DateTime dateFrom,
    required DateTime dateTo,
  });
}
