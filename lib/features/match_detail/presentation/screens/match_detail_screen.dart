import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/match_status.dart';
import '../../../../core/widgets/app_background.dart';
import '../../../../core/widgets/crest_image.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/match_detail.dart';
import '../../domain/usecases/get_match_detail.dart';

/// Pantalla de detalle de un partido. Consulta la API con el id recibido.
class MatchDetailScreen extends StatefulWidget {
  final int matchId;
  final GetMatchDetail getMatchDetail;

  const MatchDetailScreen({
    super.key,
    required this.matchId,
    required this.getMatchDetail,
  });

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  late Future<MatchDetail> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.getMatchDetail(widget.matchId);
  }

  void _retry() {
    setState(() {
      _detailFuture = widget.getMatchDetail(widget.matchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      // El AppBar incluye automáticamente el icono de retroceso
      // (porque se llegó aquí con Navigator.push).
      appBar: AppBar(title: const Text('Detalle del partido')),
      body: AppBackground(
        child: SafeArea(
          child: FutureBuilder<MatchDetail>(
            future: _detailFuture,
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
              return _DetailContent(detail: snapshot.data!);
            },
          ),
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  final MatchDetail detail;

  const _DetailContent({required this.detail});

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final DateTime local = detail.localDate;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        FadeSlideIn(child: _ScoreHero(detail: detail)),
        const SizedBox(height: 18),
        FadeSlideIn(
          index: 2,
          child: Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 8),
            child: Text(
              'INFORMACIÓN DEL PARTIDO',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: AppColors.silver.withValues(alpha: 0.8),
              ),
            ),
          ),
        ),
        FadeSlideIn(
          index: 3,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _InfoRow(
                    icon: Icons.emoji_events,
                    label: 'Liga',
                    value: detail.competitionName),
                _InfoRow(
                    icon: Icons.flag, label: 'País', value: detail.areaName),
                // Jornada: solo si aplica (no se construye el widget si no).
                if (detail.hasMatchday)
                  _InfoRow(
                      icon: Icons.format_list_numbered,
                      label: 'Jornada',
                      value: '${detail.matchday}'),
                // Estadio: solo si está disponible.
                if (detail.hasVenue)
                  _InfoRow(
                      icon: Icons.stadium,
                      label: 'Estadio',
                      value: detail.venue!),
                _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Fecha',
                    value: _dateFormat.format(local)),
                _InfoRow(
                    icon: Icons.schedule,
                    label: 'Hora',
                    value: _timeFormat.format(local),
                    showDivider: false),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Encabezado con emblema de la liga, escudos, nombres y marcador.
class _ScoreHero extends StatelessWidget {
  final MatchDetail detail;

  const _ScoreHero({required this.detail});

  @override
  Widget build(BuildContext context) {
    final bool started = MatchStatus.hasStarted(detail.status);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      decoration: BoxDecoration(
        gradient: AppColors.hero,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.cyan.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: AppColors.royal.withValues(alpha: 0.5),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: CrestImage(url: detail.competitionEmblem, size: 30),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _HeroTeam(name: detail.homeTeam, crest: detail.homeCrest),
              ),
              SizedBox(
                width: 110,
                child: Column(
                  children: [
                    const SizedBox(height: 14),
                    Text(
                      MatchStatus.scoreOrVs(
                        status: detail.status,
                        home: detail.homeScore,
                        away: detail.awayScore,
                      ),
                      key: const Key('detail_score'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: started ? 40 : 30,
                        fontWeight: FontWeight.w900,
                        color: started ? AppColors.white : AppColors.silver,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _StatusChip(detail: detail),
                  ],
                ),
              ),
              Expanded(
                child: _HeroTeam(name: detail.awayTeam, crest: detail.awayCrest),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroTeam extends StatelessWidget {
  final String name;
  final String? crest;

  const _HeroTeam({required this.name, required this.crest});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white.withValues(alpha: 0.08),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.15)),
          ),
          child: CrestImage(url: crest, size: 60),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.white,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final MatchDetail detail;

  const _StatusChip({required this.detail});

  @override
  Widget build(BuildContext context) {
    final (String label, Color color) = detail.isLive
        ? ('EN VIVO', AppColors.live)
        : detail.isFinished
            ? ('FINALIZADO', AppColors.silver)
            : ('PRÓXIMO', AppColors.cyan);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
          color: color,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: showDivider
            ? Border(
                bottom: BorderSide(
                    color: AppColors.white.withValues(alpha: 0.06)))
            : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.cyan.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.cyan),
        ),
        title: Text(
          label,
          style: const TextStyle(color: AppColors.silver, fontSize: 14),
        ),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.white,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
