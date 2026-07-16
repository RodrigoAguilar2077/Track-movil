import 'package:flutter/material.dart';

enum MemberStatus { safe, moving, offline }

class FamilyMember {
  FamilyMember({
    required this.id,
    required this.name,
    required this.relation,
    required this.place,
    required this.status,
    required this.color,
    required this.lat,
    required this.lng,
  });

  final int id;
  final String name;
  final String relation;
  String place;
  MemberStatus status;
  final Color color;
  double lat;
  double lng;
}

class AlertItem {
  AlertItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.time,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final DateTime time;
}
