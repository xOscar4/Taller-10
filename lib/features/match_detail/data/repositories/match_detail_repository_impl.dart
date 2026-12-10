import '../../../../core/error/error_handler.dart';
import '../../domain/entities/match_detail.dart';
import '../../domain/repositories/match_detail_repository.dart';
import '../datasources/match_detail_remote_data_source.dart';

/// Implementación del repositorio de detalle: convierte cualquier fallo en
/// AppException y registra el detalle técnico en consola.
class MatchDetailRepositoryImpl implements MatchDetailRepository {
  final MatchDetailRemoteDataSource remoteDataSource;

  MatchDetailRepositoryImpl(this.remoteDataSource);

  @override
  Future<MatchDetail> getMatchDetail(int matchId) async {
    try {
      return await remoteDataSource.getMatchDetail(matchId);
    } catch (e, st) {
      throw ErrorHandler.handle(e, st);
    }
  }
}
