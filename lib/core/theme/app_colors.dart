import 'package:material_ui/material_ui.dart';

/// Paleta inspirada en los colores de la Champions League:
/// azules noche profundos, acento cian y detalles plateados.
class AppColors {
  AppColors._();

  static const Color night = Color(0xFF040A2A);
  static const Color navy = Color(0xFF0B1A52);
  static const Color navyLight = Color(0xFF13286E);
  static const Color royal = Color(0xFF1B3A9E);
  static const Color cyan = Color(0xFF00D9FF);
  static const Color silver = Color(0xFFC9D1E3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color live = Color(0xFFFF3B6B);
  static const Color error = Color(0xFFFF5A7A);

  /// Fondo general de la app.
  static const LinearGradient background = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A1550), night, Color(0xFF02051A)],
    stops: [0.0, 0.55, 1.0],
  );

  /// Fondo de las tarjetas de partido.
  static const LinearGradient card = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF15307F), navy],
  );

  /// Encabezado del detalle del partido.
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [royal, navy, night],
  );
}
