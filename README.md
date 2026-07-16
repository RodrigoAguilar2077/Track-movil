# Cerca — app de ubicación familiar

Prototipo funcional en Flutter, tema oscuro + acento morado, con las 5 pantallas:
Inicio (mapa + familia), Familia (agregar/gestionar), SOS (simulación reloj → móvil),
Alertas (historial) y Ajustes.

No usa ninguna API externa todavía — el mapa es un `CustomPainter` y los datos viven
en memoria (`AppState`), así que corre sin llaves de API ni conexión a internet.

## Requisitos

- Flutter SDK instalado (`flutter --version` para confirmar). Si no lo tienes:
  https://docs.flutter.dev/get-started/install
- Un emulador Android/iOS abierto, un dispositivo físico conectado, o Chrome
  (Flutter también corre en web).

## Cómo correrla

```bash
cd cerca_app
flutter pub get
flutter run
```

Si tienes varios dispositivos/emuladores disponibles, `flutter run` te deja elegir.
Para correrla directo en el navegador:

```bash
flutter run -d chrome
```

## Estructura

```
lib/
  main.dart                 punto de entrada, tema oscuro/morado
  theme/app_colors.dart      paleta de colores de marca
  models/models.dart         FamilyMember, AlertItem
  state/app_state.dart       estado compartido (ChangeNotifier): familia, alertas, ajustes
  widgets/
    map_painter.dart         mapa dibujado a mano (grid + ruta + pines)
    common.dart               Avatar, StatCard, FamilyRow, EmptyState, ScreenHeader
  screens/
    root_shell.dart           navegación inferior + botón SOS central
    home_screen.dart          mapa + resumen de familia
    family_screen.dart        lista + hoja para agregar familiar
    sos_screen.dart           botón SOS + simulación del flujo reloj→móvil
    alerts_screen.dart        historial de alertas
    settings_screen.dart      toggles de privacidad/batería/notificaciones/reloj
```

## Siguientes pasos reales (fuera de este prototipo)

Este proyecto usa datos simulados en memoria. Para producción falta conectar:

1. **Ubicación real**: paquete `geolocator` o `location` para GPS del dispositivo.
2. **Backend**: Firebase (`firebase_core`, `cloud_firestore`, `firebase_messaging`)
   para guardar la última ubicación de cada familiar y notificar vía FCM.
3. **Mapa real**: `google_maps_flutter` o `flutter_map` (basado en Mapbox/OSM) en vez
   del `CustomPainter` de este prototipo, aplicando el estilo oscuro/morado ya definido.
4. **Wear OS**: proyecto nativo Kotlin + Compose aparte (Flutter no compila directo
   a Wear OS), comunicándose con esta app vía Firestore o la Wearable Data Layer API.
5. **Autenticación**: `firebase_auth` para las cuentas familiares.

Cada uno de estos se puede agregar sin rehacer la UI — el `AppState` actual ya está
separado de las pantallas, así que solo se reemplaza su fuente de datos.
