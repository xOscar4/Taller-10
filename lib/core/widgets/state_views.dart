import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'football_animation.dart';

/// Indicador de carga circular centrado, con un balón en el medio.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 72,
        height: 72,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            Icon(Icons.sports_soccer, size: 32, color: AppColors.white),
          ],
        ),
      ),
    );
  }
}

/// Mensaje centrado con la animación del balón rebotando
/// (por ejemplo, cuando no hay partidos).
class MessageView extends StatelessWidget {
  final String message;

  const MessageView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FootballAnimation(),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.silver,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error con mensaje comprensible y botón para reintentar.
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.error.withValues(alpha: 0.15),
                border: Border.all(
                    color: AppColors.error.withValues(alpha: 0.5), width: 1.5),
              ),
              child: const Icon(Icons.wifi_off_rounded,
                  size: 44, color: AppColors.error),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppColors.silver),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}
