import 'package:flutter/material.dart';

/// Data model untuk jadwal imunisasi.
class VaccineInfo {
  final String name;
  final List<int> doses;
  final String disease;
  final IconData icon;
  final Color color;
  final String? dbKey;

  const VaccineInfo(
    this.name,
    this.doses,
    this.disease,
    this.icon,
    this.color, {
    this.dbKey,
  });
}