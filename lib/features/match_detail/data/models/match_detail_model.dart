import '../../domain/entities/match_detail.dart';

/// Modelo de datos: convierte el JSON de GET /v4/matches/{id}
/// en la entidad [MatchDetail].
class MatchDetailModel extends MatchDetail {
  const MatchDetailModel({
    required super.id,
    required super.homeTeam,
    required super.awayTeam,
    required super.homeScore,
    required super.awayScore,
    required super.status,
    required super.competitionName,
    required super.areaName,
    required super.matchday,
    required super.stage,
    required super.venue,
    required super.utcDate,
    super.homeCrest,
    super.awayCrest,
    super.competitionEmblem,
  });

  /// Lanza [FormatException] si faltan campos obligatorios
  /// (se trata como "respuesta inválida").
  factory MatchDetailModel.fromJson(Map<String, dynamic> json) {
    final competition = json['competition'];
    final homeTeam = json['homeTeam'];
    final awayTeam = json['awayTeam'];
    final utcDate = json['utcDate'];

    if (json['id'] is! int ||
        competition is! Map<String, dynamic> ||
        homeTeam is! Map<String, dynamic> ||
        awayTeam is! Map<String, dynamic> ||
        utcDate is! String ||
        json['status'] is! String) {
      throw FormatException('Detalle de partido con estructura inválida: $json');
    }

    final area = json['area'];
    final score = json['score'];
    final fullTime = score is Map<String, dynamic> ? score['fullTime'] : null;

    return MatchDetailModel(
      id: json['id'] as int,
      homeTeam: (homeTeam['name'] as String?) ?? 'Por definir',
      awayTeam: (awayTeam['name'] as String?) ?? 'Por definir',
      homeScore: fullTime is Map<String, dynamic> ? fullTime['home'] as int? : null,
      awayScore: fullTime is Map<String, dynamic> ? fullTime['away'] as int? : null,
      status: json['status'] as String,
      competitionName: (competition['name'] as String?) ?? 'Liga',
      areaName: area is Map<String, dynamic> ? (area['name'] as String? ?? '') : '',
      matchday: json['matchday'] as int?,
      stage: json['stage'] as String?,
      venue: json['venue'] as String?,
      utcDate: DateTime.parse(utcDate).toUtc(),
      homeCrest: homeTeam['crest'] as String?,
      awayCrest: awayTeam['crest'] as String?,
      competitionEmblem: competition['emblem'] as String?,
    );
  }
}
