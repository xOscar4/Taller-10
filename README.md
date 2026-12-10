# Fútbol App — Taller 10

App móvil en Flutter que muestra los partidos de fútbol de varias ligas nacionales usando la API pública [football-data.org](https://www.football-data.org/).

## Stack tecnológico

| Tecnología | Uso |
|---|---|
| **Flutter** | Framework de la app |
| **Dio** | Cliente HTTP: peticiones REST, header de autenticación (`X-Auth-Token`) y timeouts centralizados en `lib/core/network/dio_client.dart` |
| **football-data.org (v4)** | API pública con free tier: ligas de Inglaterra, España, Alemania, Italia, Francia, Países Bajos, Portugal, Brasil, Champions League, entre otras |
| **Navigator.push** | Navegación imperativa de la pantalla principal al detalle del partido |
| **FutureBuilder** | Estados de carga, error y datos en la UI |
| **Clean Architecture + Vertical Slicing** | Capas `data` / `domain` / `presentation` agrupadas por feature |

## Historias de usuario

- **HU1 — Ver partidos del día actual:** al abrir la app se muestran los partidos de hoy agrupados por liga (equipos, marcador o `vs`, hora local). Incluye estados de carga, sin partidos y error.
- **HU2 — Filtrar partidos por fecha:** DatePicker limitado a ±30 días desde la fecha actual del dispositivo.
- **HU3 — Ver detalle de un partido:** al tocar una tarjeta se navega con `Navigator.push` al detalle (equipos, marcador, liga y país, jornada si aplica, estadio si está disponible, fecha y hora local).

## Estructura

```
lib/
├── core/
│   ├── config/        # URL base, header y timeouts de la API
│   ├── error/         # AppException y ErrorHandler (log técnico en consola)
│   ├── network/       # DioClient
│   ├── theme/         # Colores y tema
│   ├── utils/         # Reglas de estado del partido (marcador o 'vs')
│   └── widgets/       # Fondo, escudos, animaciones y vistas de estado
└── features/
    ├── matches/       # HU1 + HU2: lista de partidos por fecha
    │   ├── data/
    │   ├── domain/
    │   └── presentation/
    └── match_detail/  # HU3: detalle de un partido
        ├── data/
        ├── domain/
        └── presentation/
```

## Cómo ejecutar

1. Obtén una API key gratuita en <https://www.football-data.org/client/register>.
2. Instala dependencias:
   ```bash
   flutter pub get
   ```
3. Ejecuta pasando la key (no está escrita en el código):
   ```bash
   flutter run --dart-define=FOOTBALL_API_KEY=TU_API_KEY
   ```

> Sin la key, la API responde con error de autenticación y la app muestra un mensaje de error.

### Generar APK

```bash
flutter build apk --release --dart-define=FOOTBALL_API_KEY=TU_API_KEY
```

La APK queda en `build/app/outputs/flutter-apk/app-release.apk`.

## Pruebas

```bash
flutter test
```

Hay un test por cada escenario de los criterios de aceptación de HU1, HU2 y HU3 en `test/widget_test.dart`.

## Créditos

- Datos: [football-data.org](https://www.football-data.org/)
- Animación del balón: [LottieFiles](https://lottiefiles.com/)
