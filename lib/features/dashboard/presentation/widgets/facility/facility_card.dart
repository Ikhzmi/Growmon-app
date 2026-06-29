import 'package:flutter/material.dart';
import '../../../../../core/constants/location_constants.dart';

/// Card untuk menampilkan data fasilitas kesehatan (Puskesmas/RS).
class FacilityCard extends StatelessWidget {
  final HealthcareFacility data;
  const FacilityCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: data.color.withValues(alpha: 0.15)),
      boxShadow: [
        BoxShadow(
          color: data.color.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    padding: const EdgeInsets.all(14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: data.bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(data.icon, color: data.color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.name,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1A0A12),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              _infoRow(Icons.location_on_outlined, data.address),
              const SizedBox(height: 3),
              _infoRow(Icons.access_time_rounded, data.hours),
              if (data.phone != '-') ...[
                const SizedBox(height: 3),
                _infoRow(Icons.phone_outlined, data.phone),
              ],
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: data.bg,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            data.distance,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: data.color),
          ),
        ),
      ],
    ),
  );

  Widget _infoRow(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 12, color: const Color(0xFF9E7D89)),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B3F52), height: 1.35),
        ),
      ),
    ],
  );
}