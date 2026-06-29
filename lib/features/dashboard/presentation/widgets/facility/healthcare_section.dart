import 'package:flutter/material.dart';
import '../../../../../core/constants/location_constants.dart';
import '../../../../../core/theme/app_colors.dart';
import '../common/section_header.dart';
import '../common/toggle_tab.dart';
import 'facility_card.dart';

/// Section untuk menampilkan puskesmas/posyandu terdekat.
class HealthcareSection extends StatefulWidget {
  const HealthcareSection({super.key});
  @override
  State<HealthcareSection> createState() => _HealthcareSectionState();
}

class _HealthcareSectionState extends State<HealthcareSection> {
  bool _showPosyandu = false;

  List<HealthcareFacility> get facilityList =>
      _showPosyandu ? LocationConstants.posyanduList : LocationConstants.puskesmasList;

  @override
  Widget build(BuildContext context) {
    final list = facilityList;
    final activeColor = _showPosyandu ? AppColors.posyanduColor : AppColors.puskesmaColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(label: 'LAYANAN KESEHATAN TERDEKAT', accentColor: activeColor),
        const SizedBox(height: 14),
        Container(
          height: 42,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            children: [
              Expanded(
                child: ToggleTab(
                  label: 'Puskesmas',
                  active: !_showPosyandu,
                  activeColor: AppColors.puskesmaColor,
                  onTap: () => setState(() => _showPosyandu = false),
                ),
              ),
              Expanded(
                child: ToggleTab(
                  label: 'Posyandu',
                  active: _showPosyandu,
                  activeColor: AppColors.posyanduColor,
                  onTap: () => setState(() => _showPosyandu = true),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFFFCC02).withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline_rounded, size: 15, color: Color(0xFFF57C00)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _showPosyandu
                      ? 'Jadwal posyandu dapat berubah. Hubungi kader desa untuk konfirmasi.'
                      : 'Jam layanan dapat berubah di hari libur nasional.',
                  style: const TextStyle(fontSize: 11, color: Color(0xFFE65100), height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...list.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FacilityCard(data: f),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE0D0D8)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.map_outlined, size: 17, color: activeColor),
              const SizedBox(width: 8),
              Text('Buka di Google Maps', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: activeColor)),
              const SizedBox(width: 4),
              Icon(Icons.open_in_new_rounded, size: 13, color: activeColor),
            ],
          ),
        ),
      ],
    );
  }
}