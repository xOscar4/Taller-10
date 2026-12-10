import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../match_detail/domain/usecases/get_match_detail.dart';
import '../../../match_detail/presentation/screens/match_detail_screen.dart';
import '../../domain/entities/league_matches.dart';
import '../../domain/entities/match.dart';
import '../../domain/usecases/get_matches_by_date.dart';
import '../widgets/league_section.dart';

/// Pantalla principal.
/// HU1: al abrirse muestra automáticamente los partidos del día actual.
/// HU2: permite elegir otra fecha con un DatePicker (±30 días desde hoy).
/// HU3: al tocar una tarjeta navega al detalle con Navigator.push.
class HomeScreen extends StatefulWidget {
  final GetMatchesByDate getMatchesByDate;
  final GetMatchDetail getMatchDetail;

  /// Fecha/hora actual del dispositivo. Inyectable para pruebas.
  final DateTime Function() clock;

  const HomeScreen({
    super.key,
    required this.getMatchesByDate,
    required this.getMatchDetail,
    this.clock = DateTime.now,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String emptyMessage = 'No hay partidos programados en esta fecha';
  static const int pickerRangeDays = 30;

  late DateTime _selectedDate;
  late Future<List<LeagueMatches>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _selectedDate = _today();
    // El Future se crea fuera de build para no repetir la llamada a la API
    // en cada reconstrucción del widget.
    _matchesFuture = widget.getMatchesByDate(_selectedDate);
  }

  DateTime _today() {
    final DateTime now = widget.clock();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _pickDate() async {
    final DateTime today = _today();
    final DateTime? picked = await showDatePicker(
      context: context,
      // Se abre posicionado en la fecha que se está mostrando.
      initialDate: _selectedDate,
      currentDate: today,
      // Rango calculado desde la fecha actual del dispositivo: fuera de él,
      // las fechas aparecen deshabilitadas.
      firstDate: DateTime(today.year, today.month, today.day - pickerRangeDays),
      lastDate: DateTime(today.year, today.month, today.day + pickerRangeDays),
      helpText: 'Selecciona una fecha',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    // Cerrado sin confirmar: se mantienen la fecha y la lista actuales.
    if (picked == null || !mounted) return;

    setState(() {
      _selectedDate = DateTime(picked.year, picked.month, picked.day);
      _matchesFuture = widget.getMatchesByDate(_selectedDate);
    });
  }

  /// Navegación imperativa al detalle. Al volver (botón atrás del dispositivo
  /// o icono del AppBar) esta pantalla sigue en la pila con su estado
  /// intacto: misma fecha y misma lista, sin volver a llamar a la API.
  void _openMatchDetail(Match match) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MatchDetailScreen(
          matchId: match.id,
          getMatchDetail: widget.getMatchDetail,
        ),
      ),
    );
  }

  void _retry() {
    setState(() {
      _matchesFuture = widget.getMatchesByDate(_selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sports_soccer, color: AppColors.cyan),
            SizedBox(width: 10),
            Text('Partidos'),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('date_picker_button'),
            tooltip: 'Seleccionar fecha',
            icon: const Icon(Icons.calendar_month, color: AppColors.cyan),
            onPressed: _pickDate,
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SelectedDateBar(
                date: _selectedDate,
                isToday: _selectedDate == _today(),
                onTap: _pickDate,
              ),
              Expanded(
                child: FutureBuilder<List<LeagueMatches>>(
                  future: _matchesFuture,
                  builder: (context, snapshot) {
                    // Estado: cargando
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const LoadingView();
                    }

                    // Estado: error
                    if (snapshot.hasError) {
                      final Object error = snapshot.error!;
                      final String message = error is AppException
                          ? error.userMessage
                          : 'Ocurrió un error inesperado. Inténtalo de nuevo.';
                      return ErrorView(message: message, onRetry: _retry);
                    }

                    // Estado: datos disponibles
                    final List<LeagueMatches> leagues = snapshot.data ?? [];
                    if (leagues.isEmpty) {
                      return const FadeSlideIn(
                        child: MessageView(message: emptyMessage),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: leagues.length,
                      itemBuilder: (context, index) => FadeSlideIn(
                        index: index,
                        child: LeagueSection(
                          league: leagues[index],
                          onMatchTap: _openMatchDetail,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Píldora que indica la fecha que se está mostrando. Al tocarla se abre
/// el DatePicker.
class _SelectedDateBar extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final VoidCallback onTap;

  const _SelectedDateBar({
    required this.date,
    required this.isToday,
    required this.onTap,
  });

  static final DateFormat _format = DateFormat('dd/MM/yyyy');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(30),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(colors: [
                  AppColors.royal.withValues(alpha: 0.8),
                  AppColors.navy.withValues(alpha: 0.8),
                ]),
                border: Border.all(
                    color: AppColors.cyan.withValues(alpha: 0.5), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.cyan.withValues(alpha: 0.15),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.event, size: 18, color: AppColors.cyan),
                  const SizedBox(width: 10),
                  if (isToday) ...[
                    const Text(
                      'HOY',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.cyan,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    _format.format(date),
                    key: const Key('selected_date_text'),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.expand_more,
                      size: 18, color: AppColors.silver),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
