import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:futbol_app/core/error/app_exception.dart';
import 'package:futbol_app/features/match_detail/domain/entities/match_detail.dart';
import 'package:futbol_app/features/match_detail/domain/repositories/match_detail_repository.dart';
import 'package:futbol_app/features/match_detail/domain/usecases/get_match_detail.dart';
import 'package:futbol_app/features/match_detail/presentation/screens/match_detail_screen.dart';
import 'package:futbol_app/features/matches/domain/entities/match.dart';
import 'package:futbol_app/features/matches/domain/repositories/matches_repository.dart';
import 'package:futbol_app/features/matches/domain/usecases/get_matches_by_date.dart';
import 'package:futbol_app/features/matches/presentation/screens/home_screen.dart';

/// Repositorio falso: devuelve siempre la misma lista (o un error) y
/// cuenta cuántas veces se llamó a la "API".
/// Desactiva animaciones infinitas (Lottie) para que pumpAndSettle termine,
/// igual que la opción de accesibilidad "quitar animaciones" del dispositivo.
Widget noAnimations(BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    );

class FakeRepository implements MatchesRepository {
  final List<Match> matches;
  final Object? error;
  int calls = 0;
  FakeRepository({this.matches = const [], this.error});

  @override
  Future<List<Match>> getMatches({
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    calls++;
    if (error != null) throw error!;
    return matches;
  }
}

class PendingRepository implements MatchesRepository {
  final Future<List<Match>> future;
  PendingRepository(this.future);

  @override
  Future<List<Match>> getMatches({
    required DateTime dateFrom,
    required DateTime dateTo,
  }) =>
      future;
}

/// Repositorio falso de detalle: registra los ids consultados.
class FakeDetailRepository implements MatchDetailRepository {
  final Map<int, MatchDetail> details;
  final List<int> requestedIds = [];
  FakeDetailRepository([this.details = const {}]);

  @override
  Future<MatchDetail> getMatchDetail(int matchId) async {
    requestedIds.add(matchId);
    return details[matchId]!;
  }
}

class RecordingObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushed = [];
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      pushed.add(route);
}

MatchDetail buildDetail({
  required int id,
  String status = 'TIMED',
  int? home,
  int? away,
  int? matchday = 13,
  String? stage = 'REGULAR_SEASON',
  String? venue = 'Volksparkstadion',
  required DateTime local,
}) =>
    MatchDetail(
      id: id,
      homeTeam: 'Hamburger SV',
      awayTeam: 'FC Schalke 04',
      homeScore: home,
      awayScore: away,
      status: status,
      competitionName: 'Bundesliga',
      areaName: 'Germany',
      matchday: matchday,
      stage: stage,
      venue: venue,
      utcDate: local.toUtc(),
    );

Match buildMatch({
  required int id,
  required int competitionId,
  required String competition,
  required DateTime local,
  String status = 'TIMED',
  int? home,
  int? away,
}) =>
    Match(
      id: id,
      competitionId: competitionId,
      competitionName: competition,
      areaName: 'Area',
      homeTeam: 'Local $id',
      awayTeam: 'Visitante $id',
      homeScore: home,
      awayScore: away,
      utcDate: local.toUtc(),
      status: status,
    );

void main() {
  // "Hoy" fijo para las pruebas: 10/12/2026 a mediodía (hora local).
  final DateTime fixedNow = DateTime(2026, 12, 10, 12);
  DateTime clock() => fixedNow;

  Future<void> pumpHome(
    WidgetTester tester,
    MatchesRepository repo, {
    MatchDetailRepository? detailRepo,
    NavigatorObserver? observer,
  }) async {
    await tester.pumpWidget(MaterialApp(
      builder: noAnimations,
      navigatorObservers: [?observer],
      home: HomeScreen(
        getMatchesByDate: GetMatchesByDate(repo),
        getMatchDetail: GetMatchDetail(detailRepo ?? FakeDetailRepository()),
        clock: clock,
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openPicker(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('date_picker_button')));
    await tester.pumpAndSettle();
  }

  // Partidos de prueba: dos hoy (10/12), uno el 15/12. Nada el 20/12.
  List<Match> sampleMatches() => [
        buildMatch(
            id: 1,
            competitionId: 10,
            competition: 'Premier League',
            local: DateTime(2026, 12, 10, 15, 30)),
        buildMatch(
            id: 2,
            competitionId: 20,
            competition: 'LaLiga',
            local: DateTime(2026, 12, 10, 15, 30),
            status: 'FINISHED',
            home: 2,
            away: 1),
        buildMatch(
            id: 3,
            competitionId: 10,
            competition: 'Premier League',
            local: DateTime(2026, 12, 15, 20, 0)),
      ];

  group('HU1 - Ver partidos del día actual', () {
    testWidgets('Esc 1: lista agrupada por liga, marcador o vs, hora local',
        (tester) async {
      await pumpHome(tester, FakeRepository(matches: sampleMatches()));

      expect(find.text('Premier League · Area'), findsOneWidget);
      expect(find.text('LaLiga · Area'), findsOneWidget);
      expect(find.text('Local 1'), findsOneWidget);
      expect(find.text('Visitante 1'), findsOneWidget);
      expect(find.text('vs'), findsOneWidget);
      expect(find.text('2 - 1'), findsOneWidget);
      expect(find.text('15:30'), findsNWidgets(2));
      // El partido del 15/12 no es de hoy: no aparece.
      expect(find.text('Local 3'), findsNothing);
    });

    testWidgets('Esc 2: sin partidos muestra el mensaje centrado',
        (tester) async {
      await pumpHome(tester, FakeRepository());

      final Finder msg = find.text('No hay partidos programados en esta fecha');
      expect(msg, findsOneWidget);
      expect(
          find.ancestor(of: msg, matching: find.byType(Center)), findsWidgets);
    });

    testWidgets('Esc 3: error de API muestra mensaje comprensible',
        (tester) async {
      await pumpHome(
        tester,
        FakeRepository(
          error: const AppException(
            type: AppErrorType.rateLimit,
            statusCode: 429,
            technicalDetail: 'HTTP 429',
          ),
        ),
      );

      expect(
        find.text(
            'Se alcanzó el límite de consultas. Espera un momento e inténtalo de nuevo.'),
        findsOneWidget,
      );
    });

    testWidgets('Esc 4: mientras carga muestra indicador circular centrado',
        (tester) async {
      final Completer<List<Match>> pending = Completer();
      await tester.pumpWidget(MaterialApp(
      builder: noAnimations,
        home: HomeScreen(
          getMatchesByDate: GetMatchesByDate(PendingRepository(pending.future)),
          getMatchDetail: GetMatchDetail(FakeDetailRepository()),
          clock: clock,
        ),
      ));
      await tester.pump();

      final Finder spinner = find.byType(CircularProgressIndicator);
      expect(spinner, findsOneWidget);
      expect(find.ancestor(of: spinner, matching: find.byType(Center)),
          findsWidgets);

      pending.complete([]);
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('HU2 - Filtrar partidos por fecha', () {
    testWidgets(
        'Esc 1: elegir fecha con partidos hace nueva llamada y muestra esos partidos',
        (tester) async {
      final repo = FakeRepository(matches: sampleMatches());
      await pumpHome(tester, repo);
      expect(repo.calls, 1);

      await openPicker(tester);
      await tester.tap(find.text('15'));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();

      expect(repo.calls, 2);
      expect(find.text('15/12/2026'), findsOneWidget);
      expect(find.text('Local 3'), findsOneWidget);
      expect(find.text('20:00'), findsOneWidget);
      expect(find.text('Local 1'), findsNothing);
    });

    testWidgets('Esc 2: elegir fecha sin partidos muestra el mensaje',
        (tester) async {
      final repo = FakeRepository(matches: sampleMatches());
      await pumpHome(tester, repo);

      await openPicker(tester);
      await tester.tap(find.text('20'));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();

      expect(repo.calls, 2);
      expect(find.text('20/12/2026'), findsOneWidget);
      expect(find.text('No hay partidos programados en esta fecha'),
          findsOneWidget);
    });

    testWidgets(
        'Esc 3: rango ±30 días desde hoy y se abre en la fecha mostrada',
        (tester) async {
      await pumpHome(tester, FakeRepository(matches: sampleMatches()));

      await openPicker(tester);
      DatePickerDialog dialog =
          tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
      expect(dialog.firstDate, DateTime(2026, 11, 10));
      expect(dialog.lastDate, DateTime(2027, 1, 9));
      expect(dialog.initialDate, DateTime(2026, 12, 10));

      // Elegir el 15 y volver a abrir: se abre posicionado en el 15.
      await tester.tap(find.text('15'));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      await openPicker(tester);
      dialog = tester.widget<DatePickerDialog>(find.byType(DatePickerDialog));
      expect(dialog.initialDate, DateTime(2026, 12, 15));
      // El rango sigue calculándose desde hoy, no desde la fecha elegida.
      expect(dialog.firstDate, DateTime(2026, 11, 10));
      expect(dialog.lastDate, DateTime(2027, 1, 9));
    });

    testWidgets('Esc 3: una fecha fuera del rango no se puede seleccionar',
        (tester) async {
      await pumpHome(tester, FakeRepository(matches: sampleMatches()));

      await openPicker(tester);
      // Ir a noviembre: el 9/11 está fuera del rango (deshabilitado).
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('9'));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();

      // Tocar el 9 no cambió la selección: se mantiene la fecha de hoy.
      expect(find.text('10/12/2026'), findsOneWidget);
      expect(find.text('09/11/2026'), findsNothing);
    });

    testWidgets('Esc 4: cerrar sin confirmar mantiene fecha y lista',
        (tester) async {
      final repo = FakeRepository(matches: sampleMatches());
      await pumpHome(tester, repo);

      await openPicker(tester);
      await tester.tap(find.text('15'));
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(repo.calls, 1);
      expect(find.text('10/12/2026'), findsOneWidget);
      expect(find.text('Local 1'), findsOneWidget);
      expect(find.text('Local 2'), findsOneWidget);
    });
  });

  group('HU3 - Ver detalle de un partido', () {
    // Partido 1 (hoy 15:30) con detalle completo.
    Map<int, MatchDetail> details() => {
          1: buildDetail(id: 1, local: DateTime(2026, 12, 10, 15, 30)),
          2: buildDetail(
              id: 2,
              local: DateTime(2026, 12, 10, 15, 30),
              status: 'FINISHED',
              home: 2,
              away: 1),
          3: buildDetail(id: 3, local: DateTime(2026, 12, 15, 20, 0)),
        };

    testWidgets(
        'Esc 1: tocar la tarjeta navega con Navigator.push y consulta por id',
        (tester) async {
      final detailRepo = FakeDetailRepository(details());
      final observer = RecordingObserver();
      await pumpHome(tester, FakeRepository(matches: sampleMatches()),
          detailRepo: detailRepo, observer: observer);
      final int pushesBefore = observer.pushed.length;

      await tester.tap(find.byKey(const Key('match_card_1')));
      await tester.pumpAndSettle();

      expect(observer.pushed.length, pushesBefore + 1);
      expect(observer.pushed.last, isA<MaterialPageRoute>());
      expect(find.byType(MatchDetailScreen), findsOneWidget);
      expect(detailRepo.requestedIds, [1]);
    });

    testWidgets('Esc 2: el detalle muestra la información completa',
        (tester) async {
      await pumpHome(tester, FakeRepository(matches: sampleMatches()),
          detailRepo: FakeDetailRepository(details()));

      await tester.tap(find.byKey(const Key('match_card_1')));
      await tester.pumpAndSettle();

      expect(find.text('Hamburger SV'), findsOneWidget);
      expect(find.text('FC Schalke 04'), findsOneWidget);
      expect(find.text('vs'), findsOneWidget);
      expect(find.text('Bundesliga'), findsOneWidget);
      expect(find.text('Germany'), findsOneWidget);
      expect(find.text('Jornada'), findsOneWidget);
      expect(find.text('13'), findsOneWidget);
      expect(find.text('Estadio'), findsOneWidget);
      expect(find.text('Volksparkstadion'), findsOneWidget);
      expect(find.text('10/12/2026'), findsOneWidget);
      expect(find.text('15:30'), findsOneWidget);
    });

    testWidgets('Esc 2: partido comenzado muestra el marcador',
        (tester) async {
      await pumpHome(tester, FakeRepository(matches: sampleMatches()),
          detailRepo: FakeDetailRepository(details()));

      await tester.tap(find.byKey(const Key('match_card_2')));
      await tester.pumpAndSettle();

      final Text score =
          tester.widget<Text>(find.byKey(const Key('detail_score')));
      expect(score.data, '2 - 1');
    });

    Future<void> goToDetailFromDate15(
        WidgetTester tester, FakeRepository repo) async {
      await pumpHome(tester, repo, detailRepo: FakeDetailRepository(details()));
      // Cambiar a la fecha 15/12 antes de navegar.
      await tester.tap(find.byKey(const Key('date_picker_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('Aceptar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('match_card_3')));
      await tester.pumpAndSettle();
      expect(find.byType(MatchDetailScreen), findsOneWidget);
    }

    void expectSameHome(FakeRepository repo) {
      expect(find.byType(MatchDetailScreen), findsNothing);
      expect(find.text('15/12/2026'), findsOneWidget);
      expect(find.text('Local 3'), findsOneWidget);
      // No se volvió a llamar a la API de la lista.
      expect(repo.calls, 2);
    }

    testWidgets('Esc 3: volver con el icono del AppBar mantiene lista y fecha',
        (tester) async {
      final repo = FakeRepository(matches: sampleMatches());
      await goToDetailFromDate15(tester, repo);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expectSameHome(repo);
    });

    testWidgets(
        'Esc 3: volver con el botón atrás del dispositivo mantiene lista y fecha',
        (tester) async {
      final repo = FakeRepository(matches: sampleMatches());
      await goToDetailFromDate15(tester, repo);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expectSameHome(repo);
    });

    Future<void> pumpDetail(WidgetTester tester, MatchDetail detail) async {
      await tester.pumpWidget(MaterialApp(
      builder: noAnimations,
        home: MatchDetailScreen(
          matchId: detail.id,
          getMatchDetail:
              GetMatchDetail(FakeDetailRepository({detail.id: detail})),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('Esc 4: eliminatoria (matchday=1, LAST_16) no muestra jornada',
        (tester) async {
      await pumpDetail(
        tester,
        buildDetail(
            id: 9,
            local: DateTime(2026, 12, 10, 21),
            matchday: 1,
            stage: 'LAST_16'),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Jornada'), findsNothing);
      expect(find.byIcon(Icons.format_list_numbered), findsNothing);
      // El resto de la información sí se muestra.
      expect(find.text('Bundesliga'), findsOneWidget);
      expect(find.text('Fecha'), findsOneWidget);
    });

    testWidgets('Esc 4: sin matchday no muestra jornada',
        (tester) async {
      await pumpDetail(
        tester,
        buildDetail(
            id: 9,
            local: DateTime(2026, 12, 10, 21),
            matchday: null,
            stage: 'FINAL'),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Jornada'), findsNothing);
    });

    testWidgets('Esc 2: sin estadio disponible no se muestra el campo',
        (tester) async {
      await pumpDetail(
        tester,
        buildDetail(id: 9, local: DateTime(2026, 12, 10, 21), venue: null),
      );

      expect(find.text('Estadio'), findsNothing);
      expect(find.text('Jornada'), findsOneWidget);
    });
  });
}
