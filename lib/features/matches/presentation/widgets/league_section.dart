import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/crest_image.dart';
import '../../domain/entities/league_matches.dart';
import '../../domain/entities/match.dart';
import 'match_tile.dart';

/// Sección de una liga: encabezado con emblema, nombre de la liga y su
/// país, seguido de las tarjetas de sus partidos.
class LeagueSection extends StatelessWidget {
  final LeagueMatches league;
  final void Function(Match match) onMatchTap;

  const LeagueSection({
    super.key,
    required this.league,
    required this.onMatchTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: CrestImage(url: league.competitionEmblem, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  league.areaName.isEmpty
                      ? league.competitionName
                      : '${league.competitionName} · ${league.areaName}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.royal.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${league.matches.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.silver,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final Match m in league.matches)
          MatchTile(match: m, onTap: () => onMatchTap(m)),
      ],
    );
  }
}
