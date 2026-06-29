import 'package:flutter/material.dart';

/// Data class untuk [AnimatedStatCard].
///
/// Digunakan di Admin Dashboard untuk menampilkan ringkasan statistik
/// (mis. jumlah anak, jumlah pengukuran) dalam bentuk kartu dengan gradien.
class StatCardData {
  final IconData icon;
  final String label;
  final int value;
  final int total;
  final Color gradStart;
  final Color gradEnd;

  const StatCardData({
    required this.icon,
    required this.label,
    required this.value,
    required this.total,
    required this.gradStart,
    required this.gradEnd,
  });
}
