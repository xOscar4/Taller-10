import 'package:material_ui/material_ui.dart';

import 'core/network/dio_client.dart';
import 'core/theme/app_theme.dart';
import 'features/match_detail/data/datasources/match_detail_remote_data_source.dart';
import 'features/match_detail/data/repositories/match_detail_repository_impl.dart';
import 'features/match_detail/domain/usecases/get_match_detail.dart';
import 'features/matches/data/datasources/matches_remote_data_source.dart';
import 'features/matches/data/repositories/matches_repository_impl.dart';
import 'features/matches/domain/usecases/get_matches_by_date.dart';
import 'features/matches/presentation/screens/home_screen.dart';

void main() {
  // Composición de dependencias (data -> domain -> presentation).
  final dio = DioClient.create();

  // Feature: matches (lista de partidos)
  final getMatchesByDate = GetMatchesByDate(
    MatchesRepositoryImpl(MatchesRemoteDataSourceImpl(dio)),
  );

  // Feature: match_detail (detalle de un partido)
  final getMatchDetail = GetMatchDetail(
    MatchDetailRepositoryImpl(MatchDetailRemoteDataSourceImpl(dio)),
  );

  runApp(FutbolApp(
    getMatchesByDate: getMatchesByDate,
    getMatchDetail: getMatchDetail,
  ));
}

class FutbolApp extends StatelessWidget {
  final GetMatchesByDate getMatchesByDate;
  final GetMatchDetail getMatchDetail;

  const FutbolApp({
    super.key,
    required this.getMatchesByDate,
    required this.getMatchDetail,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fútbol App',
      debugShowCheckedModeBanner: false,
      // Español para el DatePicker y demás textos de Material.
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      // Incluye Material, Widgets y Cupertino en español.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.dark,
      home: HomeScreen(
        getMatchesByDate: getMatchesByDate,
        getMatchDetail: getMatchDetail,
      ),
    );
  }
}
