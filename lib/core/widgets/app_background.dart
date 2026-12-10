import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Fondo degradado azul noche con un brillo cian sutil, al estilo de una
/// noche de Champions.
class AppBackground extends StatelessWidget {
  final Widget child;

  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.background),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    AppColors.cyan.withValues(alpha: 0.18),
                    AppColors.cyan.withValues(alpha: 0.0),
                  ]),
                ),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
