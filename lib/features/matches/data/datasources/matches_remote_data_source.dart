import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../models/match_model.dart';

/// Fuente de datos remota: hace las peticiones REST con Dio.
abstract class MatchesRemoteDataSource {
  Future<List<MatchModel>> getMatches({
    required DateTime dateFrom,
    required DateTime dateTo,
  });
}

class MatchesRemoteDataSourceImpl implements MatchesRemoteDataSource {
  final Dio dio;

  MatchesRemoteDataSourceImpl(this.dio);

  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd');

  @override
  Future<List<MatchModel>> getMatches({
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    final Response<dynamic> response = await dio.get(
      '/matches',
      queryParameters: {
        'dateFrom': _apiDate.format(dateFrom),
        'dateTo': _apiDate.format(dateTo),
      },
    );

    final data = response.data;
    if (data is! Map<String, dynamic> || data['matches'] is! List) {
      throw FormatException(
        'Respuesta inválida de /matches (HTTP ${response.statusCode}): '
        'se esperaba un objeto con la lista "matches".',
      );
    }

    return (data['matches'] as List)
        .map((e) {
          if (e is! Map<String, dynamic>) {
            throw FormatException('Elemento de "matches" inválido: $e');
          }
          return MatchModel.fromJson(e);
        })
        .toList();
  }
}
