/// Entidad de dominio: un partido de fútbol.
class Match {
  final int id;
  final int competitionId;
  final String competitionName;
  final String areaName;
  final String homeTeam;
  final String awayTeam;
  final int? homeScore;
  final int? awayScore;

  /// Fecha y hora de inicio en UTC, tal como la entrega la API.
  final DateTime utcDate;

  /// Estado según la API: SCHEDULED, TIMED, IN_PLAY, PAUSED, FINISHED,
  /// POSTPONED, SUSPENDED, CANCELLED, AWARDED.
  final String status;

  /// URLs de escudos y emblema de la liga (pueden no venir).
  final String? homeCrest;
  final String? awayCrest;
  final String? competitionEmblem;

  const Match({
    required this.id,
    required this.competitionId,
    required this.competitionName,
    required this.areaName,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.utcDate,
    required this.status,
    this.homeCrest,
    this.awayCrest,
    this.competitionEmblem,
  });

  /// Hora de inicio convertida a la hora local del dispositivo.
  DateTime get localDate => utcDate.toLocal();

  /// En juego en este momento.
  bool get isLive => status == 'IN_PLAY' || status == 'PAUSED' || status == 'LIVE';
}
