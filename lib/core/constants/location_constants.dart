import 'package:flutter/material.dart';

class LocationConstants {
  LocationConstants._();

  // Default filter text
  static const String filterCityDefault = 'Semua Kota';

  // Healthcare facility data
  static const List<HealthcareFacility> puskesmasList = [
    HealthcareFacility(
      name: 'Puskesmas Perbaungan',
      address: 'Jl. T. Amir Hamzah No.1, Perbaungan',
      phone: '061-7951234',
      hours: 'Sen–Sab · 08.00–14.00',
      distance: '0.8 km',
      type: 'Puskesmas',
    ),
    HealthcareFacility(
      name: 'Puskesmas Pembantu Sei Buluh',
      address: 'Jl. Sei Buluh, Kec. Perbaungan',
      phone: '061-7952345',
      hours: 'Sen–Jum · 08.00–12.00',
      distance: '2.1 km',
      type: 'Puskesmas',
    ),
  ];

  static const List<HealthcareFacility> posyanduList = [
    HealthcareFacility(
      name: 'Posyandu Melati I',
      address: 'Dusun I, Kel. Tualang, Perbaungan',
      phone: '-',
      hours: 'Setiap tgl 10 · 09.00–11.00',
      distance: '0.3 km',
      type: 'Posyandu',
    ),
    HealthcareFacility(
      name: 'Posyandu Anggrek II',
      address: 'Dusun II, Kel. Bengkel, Perbaungan',
      phone: '-',
      hours: 'Setiap tgl 15 · 09.00–11.00',
      distance: '1.2 km',
      type: 'Posyandu',
    ),
    HealthcareFacility(
      name: 'Posyandu Kenanga III',
      address: 'Jl. Pasar Baru, Perbaungan',
      phone: '-',
      hours: 'Setiap tgl 20 · 08.30–10.30',
      distance: '1.8 km',
      type: 'Posyandu',
    ),
  ];
}

class HealthcareFacility {
  final String name;
  final String address;
  final String phone;
  final String hours;
  final String distance;
  final String type;

  const HealthcareFacility({
    required this.name,
    required this.address,
    required this.phone,
    required this.hours,
    required this.distance,
    required this.type,
  });

  IconData get icon => type == 'Puskesmas'
      ? Icons.local_hospital_rounded
      : Icons.child_care_rounded;

  Color get color => type == 'Puskesmas'
      ? const Color(0xFF1565C0)
      : const Color(0xFF00897B);

  Color get bg => type == 'Puskesmas'
      ? const Color(0xFFE3F2FD)
      : const Color(0xFFE0F2F1);
}