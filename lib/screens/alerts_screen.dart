import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key, required this.state});

  final AppState state;

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    return 'Hace ${diff.inHours} h';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final reversed = state.alerts.reversed.toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            const ScreenHeader(title: 'Alertas', subtitle: 'Historial de notificaciones y SOS'),
            if (reversed.isEmpty)
              const EmptyState(
                icon: Icons.notifications_off_outlined,
                text: 'No tienes alertas todavía.\nAquí verás entradas, salidas de zona y SOS.',
              )
            else
              ...reversed.map((a) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(color: a.color, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Icon(a.icon, color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.title,
                                  style: const TextStyle(
                                      color: AppColors.text, fontSize: 14, fontWeight: FontWeight.w600)),
                              Text(_timeAgo(a.time), style: const TextStyle(color: AppColors.text2, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        );
      },
    );
  }
}
