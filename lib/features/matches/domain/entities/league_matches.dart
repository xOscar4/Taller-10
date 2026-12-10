import 'match.dart';

/// Partidos agrupados por liga (competición).
class LeagueMatches {
  final int competitionId;
  final String competitionName;
  final String areaName;
  final String? competitionEmblem;
  final List<Match> matches;

  const LeagueMatches({
    required this.competitionId,
    required this.competitionName,
    required this.areaName,
    required this.matches,
    this.competitionEmblem,
  });
}
