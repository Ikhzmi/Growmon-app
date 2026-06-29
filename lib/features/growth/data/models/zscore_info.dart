import 'package:flutter/material.dart';

/// Data class untuk informasi Z-Score pada chart.
/// Digunakan untuk legend dan tooltip di growth_chart_screen.dart.
class ZScoreInfo {
  final String label;
  final Color color;

  const ZScoreInfo({
    required this.label,
    required this.color,
  });
}

/// Data class untuk legend item di chart interpretation section.
class ChartLegendItem {
  final String label;
  final Color color;
  const ChartLegendItem(this.label, this.color);
}

/// Predefined Z-Score legend items untuk growth chart.
const kZScoreLegendItems = [
  ZScoreInfo(
    label: 'BB/U (Berat terhadap Usia)',
    color: Color(0xFF8B5CF6),
  ),
  ZScoreInfo(
    label: 'TB/U (Tinggi terhadap Usia)',
    color: Color(0xFF06B6D4),
  ),
  ZScoreInfo(
    label: 'BB/TB (Berat terhadap Tinggi)',
    color: Color(0xFFF59E0B),
  ),
];