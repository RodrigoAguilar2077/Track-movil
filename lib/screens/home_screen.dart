import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../widgets/common.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen(
      {super.key, required this.state, required this.onOpenAlerts});

  final AppState state;
  final VoidCallback onOpenAlerts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        ScreenHeader(
          title: 'Hola, Tú',
          subtitle: 'Todos seguros · actualizado ahora',
          trailing:
              _BellButton(count: state.alerts.length, onTap: onOpenAlerts),
        ),
        _MapCard(state: state),
        const SizedBox(height: 14),
        Row(
          children: [
            StatCard(label: 'Familia activa', value: '${state.activeCount}'),
            const SizedBox(width: 10),
            const StatCard(label: 'Zonas seguras', value: '3'),
            const SizedBox(width: 10),
            StatCard(label: 'Alertas hoy', value: '${state.alerts.length}'),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Familia',
                style: TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
            TextButton(
              onPressed: () {},
              child: const Text('Ver todo',
                  style: TextStyle(color: AppColors.primary, fontSize: 12)),
            ),
          ],
        ),
        ...state.family.map((m) => FamilyRow(member: m)),
      ],
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          children: [
            const Center(
                child: Icon(Icons.notifications_outlined,
                    color: AppColors.text, size: 18)),
            if (count > 0)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                      color: AppColors.danger, shape: BoxShape.circle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapCard extends StatefulWidget {
  const _MapCard({required this.state});

  final AppState state;

  @override
  State<_MapCard> createState() => _MapCardState();
}

class _MapCardState extends State<_MapCard> {
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointManager;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_syncAnnotations);
  }

  @override
  void dispose() {
    widget.state.removeListener(_syncAnnotations);
    super.dispose();
  }

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;
    _pointManager = await mapboxMap.annotations.createPointAnnotationManager();
    await _syncAnnotations();
  }

  // Vuelve a dibujar todos los pines (mi ubicación + familia) cada vez que
  // AppState cambia, p. ej. cuando "Mamá" se mueve o agregas a alguien nuevo.
  Future<void> _syncAnnotations() async {
    final manager = _pointManager;
    if (manager == null) return;
    await manager.deleteAll();

    final options = <PointAnnotationOptions>[
      PointAnnotationOptions(
        geometry: Point(coordinates: Position(AppState.myLng, AppState.myLat)),
        iconColor: AppColors.primary.value,
        iconSize: 1.4,
        textField: 'Tú',
        textColor: Colors.white.value,
        textOffset: [0, 1.6],
        textSize: 11,
      ),
      for (final member in widget.state.family)
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(member.lng, member.lat)),
          iconColor: member.color.value,
          iconSize: 1.2,
          textField: member.name,
          textColor: Colors.white.value,
          textOffset: [0, 1.6],
          textSize: 11,
        ),
    ];
    await manager.createMulti(options);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: MapWidget(
              key: const ValueKey('homeMapWidget'),
              styleUri: MapboxStyles.DARK,
              cameraOptions: CameraOptions(
                center: Point(
                    coordinates: Position(AppState.myLng, AppState.myLat)),
                zoom: 13.2,
              ),
              onMapCreated: _onMapCreated,
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.bg.withOpacity(0.7),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border),
              ),
              alignment: Alignment.center,
              child: const Text('N',
                  style: TextStyle(
                      color: AppColors.text2, fontWeight: FontWeight.w700)),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bg.withOpacity(0.82),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Avatar(letter: 'M', color: AppColors.primary, size: 32),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mi ubicación',
                            style: TextStyle(
                                color: AppColors.text,
                                fontSize: 13,
                                fontWeight: FontWeight.w700)),
                        Text('Av. Reforma 120',
                            style: TextStyle(
                                color: AppColors.text2, fontSize: 11)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.safeTint,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('En vivo',
                        style: TextStyle(
                            color: AppColors.safe,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
