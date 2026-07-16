import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            const ScreenHeader(title: 'Ajustes', subtitle: 'Tu cuenta y preferencias'),
            _ToggleRow(
              title: 'Compartir ubicación',
              subtitle: 'Visible para tu familia',
              value: state.shareLocation,
              onChanged: (_) => state.toggleShareLocation(),
            ),
            _ToggleRow(
              title: 'Modo ahorro de batería',
              subtitle: 'Menos frecuencia de GPS',
              value: state.batterySaver,
              onChanged: (_) => state.toggleBatterySaver(),
            ),
            _ToggleRow(
              title: 'Notificaciones push',
              subtitle: 'Entradas y salidas de zonas',
              value: state.pushNotifications,
              onChanged: (_) => state.togglePushNotifications(),
            ),
            _ToggleRow(
              title: 'Sincronizar con reloj',
              subtitle: 'Wear OS conectado',
              value: state.syncWatch,
              onChanged: (_) => state.toggleSyncWatch(),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.dangerTint),
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.logout),
                label: const Text('Cerrar sesión'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.text2, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
            activeTrackColor: AppColors.primaryTint,
            inactiveThumbColor: AppColors.text2,
            inactiveTrackColor: AppColors.surface2,
          ),
        ],
      ),
    );
  }
}
