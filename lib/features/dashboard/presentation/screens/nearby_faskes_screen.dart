import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/child_model.dart';

class NearbyFaskesScreen extends StatelessWidget {
  final ChildModel child;

  const NearbyFaskesScreen({super.key, required this.child});

  void _openMap(BuildContext context, String query) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Membuka peta untuk: $query'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = (child.birthPlace != null && child.birthPlace!.isNotEmpty) ? child.birthPlace! : 'Sekitar Anda';
    
    final List<Map<String, String>> faskesList = [
      {
        'name': 'Puskesmas Kecamatan $city',
        'type': 'Puskesmas',
        'address': 'Klinik Tumbuh Kembang Anak',
        'distance': '1.2 km',
      },
      {
        'name': 'RSIA Bunda $city',
        'type': 'Rumah Sakit',
        'address': 'Spesialis Anak & Tumbuh Kembang',
        'distance': '3.5 km',
      },
      {
        'name': 'Klinik Anak Sehat $city',
        'type': 'Klinik',
        'address': 'Layanan Imunisasi & Konsultasi',
        'distance': '5.0 km',
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Faskes Terdekat',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(bottom: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lokasi saat ini',
                  style: AppTypography.bodySmall.copyWith(color: AppColors.textHint),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.error),
                    const SizedBox(width: 8),
                    Text(
                      city,
                      style: AppTypography.headlineSmall.copyWith(color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: faskesList.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final faskes = faskesList[index];
                return _FaskesCard(
                  name: faskes['name']!,
                  type: faskes['type']!,
                  address: faskes['address']!,
                  distance: faskes['distance']!,
                  onTap: () => _openMap(context, faskes['name']!),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FaskesCard extends StatelessWidget {
  final String name;
  final String type;
  final String address;
  final String distance;
  final VoidCallback onTap;

  const _FaskesCard({
    required this.name,
    required this.type,
    required this.address,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPuskesmas = type.toLowerCase() == 'puskesmas';
    final color = isPuskesmas ? AppColors.puskesmaColor : AppColors.primary;
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    isPuskesmas ? Icons.local_hospital_rounded : Icons.health_and_safety_rounded,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              type,
                              style: AppTypography.labelSmall.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            distance,
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        name,
                        style: AppTypography.headlineSmall.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        address,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
