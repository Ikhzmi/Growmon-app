import 'package:flutter/material.dart';

/// Data class untuk kartu resep MPASI.
class MpasiCard {
  final String stage;
  final String title;
  final String duration;
  final String difficulty;
  final List<String> steps;
  final String nutrition;
  final Color color;
  final Color bg;
  final IconData icon;

  const MpasiCard({
    required this.stage,
    required this.title,
    required this.duration,
    required this.difficulty,
    required this.steps,
    required this.nutrition,
    required this.color,
    required this.bg,
    required this.icon,
  });
}