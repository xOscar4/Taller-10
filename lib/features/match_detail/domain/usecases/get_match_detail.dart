import '../entities/match_detail.dart';
import '../repositories/match_detail_repository.dart';

/// Caso de uso: obtener el detalle de un partido por su id.
class GetMatchDetail {
  final MatchDetailRepository repository;

  GetMatchDetail(this.repository);

  Future<MatchDetail> call(int matchId) => repository.getMatchDetail(matchId);
}
