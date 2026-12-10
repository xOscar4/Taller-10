import 'package:dio/dio.dart';

import '../models/match_detail_model.dart';

/// Fuente de datos remota del detalle de partido.
abstract class MatchDetailRemoteDataSource {
  Future<MatchDetailModel> getMatchDetail(int matchId);
}

class MatchDetailRemoteDataSourceImpl implements MatchDetailRemoteDataSource {
  final Dio dio;

  MatchDetailRemoteDataSourceImpl(this.dio);

  @override
  Future<MatchDetailModel> getMatchDetail(int matchId) async {
    final Response<dynamic> response = await dio.get('/matches/$matchId');

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw FormatException(
        'Respuesta inválida de /matches/$matchId (HTTP ${response.statusCode}): '
        'se esperaba un objeto JSON.',
      );
    }
    return MatchDetailModel.fromJson(data);
  }
}
