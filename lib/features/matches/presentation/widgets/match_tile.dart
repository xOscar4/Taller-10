import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/match_status.dart';
import '../../../../core/widgets/crest_image.dart';
import '../../domain/entities/match.dart';

/// Tarjeta de un partido: escudos y nombres de los equipos local y
/// visitante, marcador o 'vs' y hora de inicio en hora local.
/// Al tocarla se abre el detalle del partido.
class MatchTile extends StatelessWidget {
  final Match match;
  final VoidCallback onTap;

  const MatchTile({super.key, required this.match, required this.onTap});

  static final DateFormat _timeFormat = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final bool started = MatchStatus.hasStarted(match.status);

    return Card(
      key: Key('match_card_${match.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: Ink(
        decoration: const BoxDecoration(gradient: AppColors.card),
        child: InkWell(
          onTap: onTap,
          splashColor: AppColors.cyan.withValues(alpha: 0.15),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: _TeamColumn(name: match.homeTeam, crest: match.homeCrest),
                ),
                SizedBox(
                  width: 96,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (match.isLive) const _LiveBadge(),
                      Text(
                        MatchStatus.scoreOrVs(
                          status: match.status,
                          home: match.homeScore,
                          away: match.awayScore,
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: started ? 24 : 18,
                          fontWeight: FontWeight.w900,
                          color: started ? AppColors.white : AppColors.silver,
                          letterSpacing: started ? 1 : 2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.cyan.withValues(alpha: 0.12),
                          border: Border.all(
                              color: AppColors.cyan.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          _timeFormat.format(match.localDate),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.cyan,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _TeamColumn(name: match.awayTeam, crest: match.awayCrest),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  final String name;
  final String? crest;

  const _TeamColumn({required this.name, required this.crest});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CrestImage(url: crest, size: 40),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.live,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'EN VIVO',
        style: TextStyle(
            fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.white),
      ),
    );
  }
}
