import '../../../../core/error/error_handler.dart';
import '../../domain/entities/match.dart';
import '../../domain/repositories/matches_repository.dart';
import '../datasources/matches_remote_data_source.dart';

/// Implementación del repositorio: delega en la fuente remota y convierte
/// cualquier fallo en un AppException (registrando el detalle en consola).
class MatchesRepositoryImpl implements MatchesRepository {
  final MatchesRemoteDataSource remoteDataSource;

  MatchesRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Match>> getMatches({
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    try {
      return await remoteDataSource.getMatches(
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
    } catch (e, st) {
      throw ErrorHandler.handle(e, st);
    }
  }
}
