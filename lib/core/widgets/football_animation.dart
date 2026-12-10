import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Animación Lottie de un balón rebotando (assets/animations/jumping_ball.json).
///
/// Respeta la opción de accesibilidad "quitar animaciones" del dispositivo:
/// en ese caso se muestra el primer cuadro sin moverse.
/// Si el archivo no se puede cargar, muestra un ícono de balón.
class FootballAnimation extends StatelessWidget {
  static const String asset = 'assets/animations/jumping_ball.json';

  final double height;

  const FootballAnimation({super.key, this.height = 170});

  @override
  Widget build(BuildContext context) {
    final bool animate = !MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: height,
      // El JSON es de 256x512 (proporción 1:2).
      width: height / 2,
      child: Lottie.asset(
        asset,
        animate: animate,
        repeat: true,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Icon(
          Icons.sports_soccer,
          size: height * 0.4,
          color: AppColors.cyan,
        ),
      ),
    );
  }
}
