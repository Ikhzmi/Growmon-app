import 'package:flutter/material.dart';

/// Data class untuk grup usia MPASI.
class AgeGroup {
  final String label;
  final String note;
  final List<DayMenu> menus;
  final Color color;
  final Color bg;
  final IconData icon;

  const AgeGroup({
    required this.label,
    required this.note,
    required this.menus,
    required this.color,
    required this.bg,
    required this.icon,
  });
}

/// Data class untuk menu harian.
class DayMenu {
  final String day;
  final String note;
  final List<Meal> meals;
  final Color color;
  final Color bg;
  final IconData icon;

  const DayMenu({
    required this.day,
    required this.note,
    required this.meals,
    required this.color,
    required this.bg,
    required this.icon,
  });
}

/// Data class untuk meal (sarapan/siang/malam).
class Meal {
  final String time;
  final String name;
  final String detail;
  final IconData icon;
  final Color color;
  final Color bg;

  const Meal({
    required this.time,
    required this.name,
    required this.detail,
    required this.icon,
    required this.color,
    required this.bg,
  });
}