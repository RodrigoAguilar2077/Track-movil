# Configurar Mapbox nativo (Android / iOS)

El código Dart ya está listo (`lib/`), pero Mapbox también necesita configuración
**nativa**, y eso vive en las carpetas `android/` e `ios/` que Flutter genera
automáticamente — este proyecto todavía no las tiene, porque se armó a mano sin
el SDK de Flutter instalado aquí. Sigue estos pasos en tu máquina, en orden:

## 1. Genera las carpetas nativas

```bash
cd cerca_app
flutter create .
```

Esto crea `android/`, `ios/`, `web/`, etc. sin tocar tu carpeta `lib/`.

## 2. Consigue DOS tokens distintos de Mapbox (esto es lo que casi todos confunden)

- **Token público** (`pk.xxx...`) — el que ya me diste. Sirve para que el mapa
  cargue estilos y tiles en tiempo de ejecución. Es seguro que viaje dentro de
  la app.
- **Token de descargas / secreto** (`sk.xxx...`, con el permiso `Downloads:Read`)
  — uno **distinto**, que generas en tu cuenta de Mapbox → Tokens → Create a
  token → marcas `Downloads:Read`. Este es el que Gradle necesita para poder
  *descargar* el SDK de Mapbox al compilar. **Nunca lo pongas en el código ni
  lo subas a git** — solo vive en tu máquina.

Si usas el token público donde va el secreto (o viceversa), el build falla con
un error 401/403 al intentar bajar `com.mapbox.maps:android`.

## 3. Configura el token de descargas en Gradle

Crea (o edita) `~/.gradle/gradle.properties` en tu máquina —**no** dentro del
repo del proyecto— y agrega:

```properties
MAPBOX_DOWNLOADS_TOKEN=sk.TU_TOKEN_SECRETO_CON_DOWNLOADS_READ
```

## 4. Agrega el repositorio de Mapbox en `android/settings.gradle.kts`

Dentro de `dependencyResolutionManagement { repositories { ... } }` agrega:

```kotlin
maven {
    url = uri("https://api.mapbox.com/downloads/v2/releases/maven")
    authentication { create<BasicAuthentication>("basic") }
    credentials {
        username = "mapbox"
        password = providers.gradleProperty("MAPBOX_DOWNLOADS_TOKEN").getOrElse("")
    }
}
```

## 5. Agrega el token público al `AndroidManifest.xml`

En `android/app/src/main/AndroidManifest.xml`, dentro de `<application>`:

```xml
<meta-data
    android:name="com.mapbox.token"
    android:value="TU_TOKEN_AQUÍ" />
```

(Ya lo dejé como valor por defecto en `lib/main.dart` también, así que en Dart
no tienes que tocar nada — pero Mapbox en Android busca este meta-data además.)

Agrega también los permisos de ubicación en el mismo `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

## 6. minSdkVersion

Mapbox requiere `minSdkVersion 21` o mayor. En `android/app/build.gradle.kts`,
dentro de `defaultConfig`, confirma:

```kotlin
minSdk = 21
```

## 7. iOS (si vas a probar en iPhone/simulador)

En `ios/Runner/Info.plist` agrega:

```xml
<key>MBXAccessToken</key>
<string>TU_TOKEN_AQUÍ</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>Necesitamos tu ubicación para mostrarla a tu familia en el mapa</string>
```

Y el token de descargas secreto va en `~/.netrc`:

```
machine api.mapbox.com
login mapbox
password sk.TU_TOKEN_SECRETO_CON_DOWNLOADS_READ
```

## 8. Corre

```bash
flutter pub get
flutter run
```

## Nota de seguridad sobre el token que compartiste en el chat

El token público (`pk...`) que me pasaste es, por diseño, seguro de incluir en
el bundle de una app — cualquiera puede extraerlo de un APK de todos modos, por
eso Mapbox lo hace público. Aun así, en tu dashboard de Mapbox puedes restringir
ese token por *URL/bundle ID* para que solo funcione desde tu app, lo cual es
buena práctica antes de publicar en producción. El token secreto (`sk...` con
`Downloads:Read`) es el que sí debes mantener fuera de git y del código fuente
siempre.
