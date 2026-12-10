import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Escudo de un equipo o emblema de una liga (PNG o SVG desde la API).
/// Si no hay URL o la imagen falla, muestra un escudo genérico.
class CrestImage extends StatelessWidget {
  final String? url;
  final double size;

  const CrestImage({super.key, required this.url, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Icon(
      Icons.shield_outlined,
      size: size * 0.9,
      color: AppColors.silver.withValues(alpha: 0.6),
    );

    final String? u = url;
    if (u == null || u.isEmpty) {
      return SizedBox(width: size, height: size, child: Center(child: fallback));
    }

    final Widget image = u.toLowerCase().endsWith('.svg')
        ? SvgPicture.network(
            u,
            width: size,
            height: size,
            placeholderBuilder: (_) => fallback,
            errorBuilder: (_, _, _) => fallback,
          )
        : Image.network(
            u,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => fallback,
          );

    return SizedBox(width: size, height: size, child: image);
  }
}
