import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'screens/root_shell.dart';
import 'theme/app_colors.dart';

const String _mapboxToken = String.fromEnvironment(
  'MAPBOX_TOKEN',
  defaultValue: 'TU_TOKEN_AQUÍ',
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MapboxOptions.setAccessToken(_mapboxToken);
  runApp(const CercaApp());
}

class CercaApp extends StatelessWidget {
  const CercaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cerca',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          surface: AppColors.surface,
          error: AppColors.danger,
        ),
        fontFamily: 'Roboto',
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.surface2,
          contentTextStyle: TextStyle(color: AppColors.text),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: const RootShell(),
    );
  }
}
