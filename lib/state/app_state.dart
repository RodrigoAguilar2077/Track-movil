import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';

class AppState extends ChangeNotifier {
  AppState() {
    _startMovementSimulation();
  }

  // Coordenadas de ejemplo (CDMX, zona Reforma). Reemplázalas por las reales
  // de tu familia o por las que reciba tu backend (Firestore, GPS, etc.)
  static const double myLat = 19.4270;
  static const double myLng = -99.1677;

  final List<FamilyMember> family = [
    FamilyMember(
      id: 1,
      name: 'Papá',
      relation: 'Papá',
      place: 'Casa',
      status: MemberStatus.safe,
      color: AppColors.safe,
      lat: myLat + 0.006,
      lng: myLng - 0.004,
    ),
    FamilyMember(
      id: 2,
      name: 'Ana',
      relation: 'Hija',
      place: 'Escuela primaria',
      status: MemberStatus.safe,
      color: const Color(0xFF38BDF8),
      lat: myLat + 0.010,
      lng: myLng + 0.003,
    ),
    FamilyMember(
      id: 3,
      name: 'Mamá',
      relation: 'Mamá',
      place: 'En camino a casa',
      status: MemberStatus.moving,
      color: const Color(0xFFF472B6),
      lat: myLat - 0.005,
      lng: myLng + 0.008,
    ),
  ];

  final List<AlertItem> alerts = [];

  bool shareLocation = true;
  bool batterySaver = false;
  bool pushNotifications = true;
  bool syncWatch = true;

  Timer? _movementTimer;
  final Random _rng = Random();

  void _startMovementSimulation() {
    _movementTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      final mama = family.firstWhere((f) => f.id == 3);
      // ~0.0006° ≈ 60-70 metros por tick, para simular que "camina" en el mapa real
      mama.lat += (_rng.nextDouble() * 0.0012 - 0.0006);
      mama.lng += (_rng.nextDouble() * 0.0012 - 0.0006);
      notifyListeners();
    });
  }

  void addFamilyMember(String name, String relation, Color color) {
    family.add(
      FamilyMember(
        id: DateTime.now().millisecondsSinceEpoch,
        name: name,
        relation: relation,
        place: 'Invitación pendiente',
        status: MemberStatus.offline,
        color: color,
        lat: myLat + (_rng.nextDouble() * 0.02 - 0.01),
        lng: myLng + (_rng.nextDouble() * 0.02 - 0.01),
      ),
    );
    notifyListeners();
  }

  void addAlert(AlertItem item) {
    alerts.add(item);
    notifyListeners();
  }

  void toggleShareLocation() {
    shareLocation = !shareLocation;
    notifyListeners();
  }

  void toggleBatterySaver() {
    batterySaver = !batterySaver;
    notifyListeners();
  }

  void togglePushNotifications() {
    pushNotifications = !pushNotifications;
    notifyListeners();
  }

  void toggleSyncWatch() {
    syncWatch = !syncWatch;
    notifyListeners();
  }

  int get activeCount =>
      family.where((f) => f.status != MemberStatus.offline).length;

  @override
  void dispose() {
    _movementTimer?.cancel();
    super.dispose();
  }
}
