import '../entities/league_matches.dart';
import '../entities/match.dart';
import '../repositories/matches_repository.dart';

/// Caso de uso: obtener los partidos de un día concreto (según la hora local
/// del dispositivo) agrupados por liga.
///
/// HU1: al iniciar la app se llama con la fecha actual.
/// HU2: se llama con la fecha elegida en el DatePicker.
class GetMatchesByDate {
  final MatchesRepository repository;

  GetMatchesByDate(this.repository);

  Future<List<LeagueMatches>> call(DateTime date) async {
    final DateTime startOfDayLocal = DateTime(date.year, date.month, date.day);
    final DateTime endOfDayLocal = DateTime(date.year, date.month, date.day + 1);

    // La API filtra por fecha UTC. El día local puede abarcar dos fechas UTC,
    // así que se pide un rango que cubra todo el día local y luego se filtra.
    final DateTime utcStart = startOfDayLocal.toUtc();
    final DateTime utcEnd = endOfDayLocal.toUtc();
    final DateTime dateFrom =
        DateTime.utc(utcStart.year, utcStart.month, utcStart.day);
    final DateTime dateTo =
        DateTime.utc(utcEnd.year, utcEnd.month, utcEnd.day + 1);

    final List<Match> matches = await repository.getMatches(
      dateFrom: dateFrom,
      dateTo: dateTo,
    );

    final List<Match> dayMatches = matches.where((m) {
      final DateTime local = m.localDate;
      return !local.isBefore(startOfDayLocal) && local.isBefore(endOfDayLocal);
    }).toList()
      ..sort((a, b) => a.utcDate.compareTo(b.utcDate));

    return _groupByLeague(dayMatches);
  }

  List<LeagueMatches> _groupByLeague(List<Match> matches) {
    final Map<int, List<Match>> grouped = {};
    for (final Match m in matches) {
      grouped.putIfAbsent(m.competitionId, () => []).add(m);
    }

    return grouped.values
        .map((list) => LeagueMatches(
              competitionId: list.first.competitionId,
              competitionName: list.first.competitionName,
              areaName: list.first.areaName,
              competitionEmblem: list.first.competitionEmblem,
              matches: list,
            ))
        .toList()
      ..sort((a, b) => a.competitionName.compareTo(b.competitionName));
  }
}
