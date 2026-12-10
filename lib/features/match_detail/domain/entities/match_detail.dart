/// Entidad de dominio: información completa de un partido.
class MatchDetail {
  final int id;
  final String homeTeam;
  final String awayTeam;
  final int? homeScore;
  final int? awayScore;
  final String status;
  final String competitionName;

  /// País (o región, p. ej. "Europe" en la Champions) de la competición.
  final String areaName;

  final int? matchday;

  /// Fase: REGULAR_SEASON, GROUP_STAGE, LEAGUE_STAGE, LAST_16, FINAL, ...
  final String? stage;

  final String? venue;
  final DateTime utcDate;

  /// URLs de escudos y emblema de la liga (pueden no venir).
  final String? homeCrest;
  final String? awayCrest;
  final String? competitionEmblem;

  const MatchDetail({
    this.homeCrest,
    this.awayCrest,
    this.competitionEmblem,
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.status,
    required this.competitionName,
    required this.areaName,
    required this.matchday,
    required this.stage,
    required this.venue,
    required this.utcDate,
  });

  /// Fases que se juegan por jornadas.
  static const Set<String> _stagesWithMatchdays = {
    'REGULAR_SEASON',
    'GROUP_STAGE',
    'LEAGUE_STAGE',
  };

  /// La jornada solo aplica si la API la informa y la fase es de liga.
  /// En eliminatorias (LAST_16, QUARTER_FINALS, FINAL, ...) la API puede
  /// devolver matchday = 1, pero no es una jornada real: no se muestra.
  bool get hasMatchday =>
      matchday != null &&
      (stage == null || _stagesWithMatchdays.contains(stage));

  bool get hasVenue => venue != null && venue!.trim().isNotEmpty;

  DateTime get localDate => utcDate.toLocal();

  bool get isLive => status == 'IN_PLAY' || status == 'PAUSED' || status == 'LIVE';
  bool get isFinished => status == 'FINISHED' || status == 'AWARDED';
}
