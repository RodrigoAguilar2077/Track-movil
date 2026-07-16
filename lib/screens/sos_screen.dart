import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _FlowStep {
  _FlowStep(this.icon, this.title, this.text, this.color);
  final IconData icon;
  final String title;
  final String text;
  final Color color;
}

class _SosScreenState extends State<SosScreen> {
  bool _sending = false;
  bool _finished = false;
  final List<_FlowStep> _visibleSteps = [];

  final _steps = [
    _FlowStep(Icons.watch_outlined, 'Reloj', 'Vibrando · enviando alerta...',
        AppColors.primary),
    _FlowStep(Icons.cloud_outlined, 'Firebase / FCM',
        'Notificación push enviada', AppColors.text2),
    _FlowStep(Icons.phone_iphone, 'Tu móvil', 'Mapa abierto automáticamente',
        AppColors.safe),
    _FlowStep(Icons.groups_outlined, 'Familia notificada',
        'Ubicación en tiempo real compartida', AppColors.danger),
  ];

  Future<void> _trigger() async {
    setState(() {
      _sending = true;
      _finished = false;
      _visibleSteps.clear();
    });

    for (final step in _steps) {
      await Future.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      setState(() => _visibleSteps.add(step));
    }

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    widget.state.addAlert(AlertItem(
      title: 'Alerta SOS enviada',
      subtitle: 'Compartida con toda tu familia',
      icon: Icons.warning_amber_rounded,
      color: AppColors.danger,
      time: DateTime.now(),
    ));
    setState(() => _finished = true);
  }

  void _reset() {
    setState(() {
      _sending = false;
      _finished = false;
      _visibleSteps.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Emergencia',
              style: TextStyle(
                  color: AppColors.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Toca el botón para simular una alerta',
              style: TextStyle(color: AppColors.text2, fontSize: 12)),
          const SizedBox(height: 24),
          Expanded(
            child: _sending ? _buildFlow() : _buildIdle(),
          ),
        ],
      ),
    );
  }

  Widget _buildIdle() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 150,
          height: 150,
          child: Center(
            child: GestureDetector(
              onTap: _trigger,
              child: Container(
                width: 112,
                height: 112,
                decoration: const BoxDecoration(
                    color: AppColors.danger, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Text('SOS',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Envía tu ubicación en tiempo real a tus contactos de emergencia al instante',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.text2, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildFlow() {
    return ListView(
      children: [
        ..._visibleSteps.map((s) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 300),
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                    offset: Offset(0, (1 - value) * 8), child: child),
              ),
              child: _buildStepTile(s),
            )),
        if (_finished)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _reset,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.text,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Reiniciar simulación'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStepTile(_FlowStep s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(s.icon, color: s.color, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.title,
                  style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
              Text(s.text,
                  style: const TextStyle(color: AppColors.text2, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
