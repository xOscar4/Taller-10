import '../../domain/entities/match.dart';

/// Modelo de datos: sabe convertir el JSON de football-data.org
/// en la entidad de dominio [Match].
class MatchModel extends Match {
  const MatchModel({
    required super.id,
    required super.competitionId,
    required super.competitionName,
    required super.areaName,
    required super.homeTeam,
    required super.awayTeam,
    required super.homeScore,
    required super.awayScore,
    required super.utcDate,
    required super.status,
    super.homeCrest,
    super.awayCrest,
    super.competitionEmblem,
  });

  /// Lanza [FormatException] si faltan campos obligatorios
  /// (se trata como "respuesta inválida").
  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final competition = json['competition'];
    final homeTeam = json['homeTeam'];
    final awayTeam = json['awayTeam'];
    final utcDate = json['utcDate'];

    if (json['id'] is! int ||
        competition is! Map<String, dynamic> ||
        competition['id'] is! int ||
        homeTeam is! Map<String, dynamic> ||
        awayTeam is! Map<String, dynamic> ||
        utcDate is! String ||
        json['status'] is! String) {
      throw FormatException('Partido con estructura inválida: $json');
    }

    final area = json['area'];
    final score = json['score'];
    final fullTime = score is Map<String, dynamic> ? score['fullTime'] : null;

    return MatchModel(
      id: json['id'] as int,
      competitionId: competition['id'] as int,
      competitionName: (competition['name'] as String?) ?? 'Liga',
      areaName: area is Map<String, dynamic> ? (area['name'] as String? ?? '') : '',
      homeTeam: (homeTeam['name'] as String?) ?? 'Por definir',
      awayTeam: (awayTeam['name'] as String?) ?? 'Por definir',
      homeScore: fullTime is Map<String, dynamic> ? fullTime['home'] as int? : null,
      awayScore: fullTime is Map<String, dynamic> ? fullTime['away'] as int? : null,
      utcDate: DateTime.parse(utcDate).toUtc(),
      status: json['status'] as String,
      homeCrest: homeTeam['crest'] as String?,
      awayCrest: awayTeam['crest'] as String?,
      competitionEmblem: competition['emblem'] as String?,
    );
  }
}
