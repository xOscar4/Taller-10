/// Reglas compartidas sobre el estado de un partido de football-data.org.
class MatchStatus {
  MatchStatus._();

  /// Estados en los que el partido ya comenzó: se muestra el marcador.
  /// Cualquier otro (SCHEDULED, TIMED, POSTPONED, CANCELLED) muestra 'vs'.
  static const Set<String> _started = {
    'IN_PLAY',
    'PAUSED',
    'LIVE',
    'FINISHED',
    'SUSPENDED',
    'AWARDED',
  };

  static bool hasStarted(String status) => _started.contains(status);

  /// Texto central de un partido: marcador si comenzó, 'vs' si no.
  static String scoreOrVs({
    required String status,
    required int? home,
    required int? away,
  }) =>
      hasStarted(status) ? '${home ?? 0} - ${away ?? 0}' : 'vs';
}
