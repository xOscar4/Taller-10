import '../entities/match_detail.dart';

/// Contrato del repositorio de detalle de partido (capa de dominio).
abstract class MatchDetailRepository {
  /// Lanza [AppException] si la consulta falla.
  Future<MatchDetail> getMatchDetail(int matchId);
}
