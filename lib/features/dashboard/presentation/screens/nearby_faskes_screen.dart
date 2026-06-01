import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/models/parent_model.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class FaskesItem {
  final int no;
  final String kabupaten;
  final String kecamatan;
  final String kelurahan;
  final String nama;
  final String jenis;
  final String alamat;
  final String mapsUrl;

  const FaskesItem({
    required this.no,
    required this.kabupaten,
    required this.kecamatan,
    required this.kelurahan,
    required this.nama,
    required this.jenis,
    required this.alamat,
    required this.mapsUrl,
  });
}

const List<FaskesItem> _allFaskes = [
  FaskesItem(
    no: 1,
    kabupaten: 'Kabupaten Deli Serdang',
    kecamatan: 'Pantai Labu',
    kelurahan: 'Pantai Labu Pekan',
    nama: 'UPT Puskesmas Pantai Labu',
    jenis: 'Puskesmas Induk',
    alamat:
        'Jl. Pantai Labu Kota, Perkebunan Ramunia, Kec. Pantai Labu, Kabupaten Deli Serdang, Sumatera Utara 20553',
    mapsUrl: 'https://maps.app.goo.gl/nkkqKTjrFtfeCjmb6',
  ),
  FaskesItem(
    no: 2,
    kabupaten: 'Kabupaten Deli Serdang',
    kecamatan: 'Pantai Labu',
    kelurahan: 'Denai Lama',
    nama: 'Pustu Denai Lama',
    jenis: 'Puskesmas Pembantu',
    alamat:
        'Jl. Utama, Binjai Bakung, Kec. Pantai Labu, Kabupaten Deli Serdang, Sumatera Utara 20987',
    mapsUrl: 'https://maps.app.goo.gl/6ALhHwTXLdujPz2Z9',
  ),
  FaskesItem(
    no: 3,
    kabupaten: 'Kabupaten Deli Serdang',
    kecamatan: 'Pantai Labu',
    kelurahan: 'Paluh Sibaji',
    nama: 'Pustu Paluh Sibaji',
    jenis: 'Puskesmas Pembantu',
    alamat:
        'Jl. Pancang Jermal, Paluh Sibaji, Kec. Pantai Labu, Kabupaten Deli Serdang, Sumatera Utara',
    mapsUrl: 'https://maps.app.goo.gl/FKdnugsrTJm3AULd7',
  ),
  FaskesItem(
    no: 4,
    kabupaten: 'Kabupaten Deli Serdang',
    kecamatan: 'Pantai Labu',
    kelurahan: 'Tengah',
    nama: 'Pustu Tengah',
    jenis: 'Puskesmas Pembantu',
    alamat:
        'Gg. Rukun, Sei Tuan, Kec. Pantai Labu, Kabupaten Deli Serdang, Sumatera Utara 20553',
    mapsUrl: 'https://maps.app.goo.gl/neUmQ8uD2nf1zroGA',
  ),
  FaskesItem(
    no: 28,
    kabupaten: 'Kota Medan',
    kecamatan: 'Medan Polonia',
    kelurahan: 'Polonia',
    nama: 'UPT Puskesmas Polonia',
    jenis: 'Puskesmas Induk',
    alamat:
        'Gg. A Jl. Pendidikan, Polonia, Kec. Medan Polonia, Kota Medan, Sumatera Utara 20157',
    mapsUrl: 'https://maps.app.goo.gl/zcHhwHbGsz2baHGF8',
  ),
];

class NearbyFaskesScreen extends ConsumerWidget {
  final ChildModel child;

  const NearbyFaskesScreen({super.key, required this.child});

  Future<void> _launchMaps(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak dapat membuka Google Maps.')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.primary,
                size: 16,
                semanticLabel: 'Kembali',
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondaryLight.withValues(alpha: 0.06),
              ),
            ),
          ),

          SafeArea(
            child: currentUserAsync.when(
              loading: () => _buildLoadingState(),
              error: (err, _) => _buildComingSoon(context),
              data: (parent) {
                if (parent == null) {
                  return _buildComingSoon(context);
                }

                final rawKec = parent.kecamatan ?? '';
                final normalizedKec = rawKec.trim().toLowerCase();
                final isPantaiLabu = normalizedKec.contains('pantai labu');
                final isPolonia = normalizedKec.contains('polonia');

                if (!isPantaiLabu && !isPolonia) {
                  return _buildComingSoon(context);
                }

                final matchedKecamatan =
                    isPantaiLabu ? 'Pantai Labu' : 'Medan Polonia';
                final faskesList =
                    _allFaskes.where((f) {
                      if (isPantaiLabu) {
                        return f.kecamatan.toLowerCase().contains(
                          'pantai labu',
                        );
                      } else {
                        return f.kecamatan.toLowerCase().contains('polonia');
                      }
                    }).toList();

                if (faskesList.isEmpty) {
                  return _buildComingSoon(context);
                }

                return _buildFaskesList(
                  context,
                  parent,
                  matchedKecamatan,
                  faskesList,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Shimmer.fromColors(
        baseColor: const Color(0xFFE8D0DC),
        highlightColor: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Container(
              height: 35,
              width: 220,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              height: 90,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              height: 22,
              width: 140,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: 2,
                padding: EdgeInsets.zero,
                itemBuilder:
                    (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComingSoon(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.05),
                  ),
                ),
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: AppColors.primaryLight.withValues(alpha: 0.2),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF8FA3), AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.explore_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB1C2), Color(0xFFFFE4EC)],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: AppColors.primaryLight.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'SEGERA HADIR',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Pencarian Faskes Terdekat',
            textAlign: TextAlign.center,
            style: AppTypography.displayMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              'Kami sedang mempersiapkan fitur navigasi interaktif untuk memetakan Posyandu, Puskesmas, dan klinik spesialis tumbuh kembang anak terdekat dari lokasi Anda.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.5),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.04),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yang akan tersedia nanti:',
                  style: AppTypography.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  icon: Icons.my_location_rounded,
                  color: AppColors.primary,
                  title: 'Pemetaan Faskes Real-time',
                  description:
                      'Menemukan klinik & posyandu terdekat berbasis GPS.',
                ),
                const Divider(height: 24, color: AppColors.divider),
                _buildFeatureItem(
                  icon: Icons.event_available_rounded,
                  color: AppColors.secondary,
                  title: 'Layanan & Jadwal Operasional',
                  description:
                      'Informasi lengkap imunisasi, jam buka, dan dokter.',
                ),
                const Divider(height: 24, color: AppColors.divider),
                _buildFeatureItem(
                  icon: Icons.directions_car_rounded,
                  color: AppColors.puskesmaColor,
                  title: 'Navigasi Instan',
                  description: 'Terhubung langsung dengan Google Maps & Waze.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradientH,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                'Kembali ke Dashboard',
                style: AppTypography.labelLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                description,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textHint,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFaskesList(
    BuildContext context,
    ParentModel parent,
    String kecName,
    List<FaskesItem> faskesList,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      itemCount: faskesList.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Faskes Terdekat',
                style: AppTypography.displayMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.05),
                      AppColors.secondary.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.my_location_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kecamatan: $kecName',
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            parent.address ?? 'Alamat tidak lengkap',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daftar Layanan Kesehatan',
                    style: AppTypography.headlineSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${faskesList.length} Faskes',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          );
        }

        final faskes = faskesList[index - 1];
        final isInduk = faskes.jenis.contains('Induk');
        final badgeColor =
            isInduk ? AppColors.puskesmaColor : AppColors.posyanduColor;
        final badgeBg = isInduk ? AppColors.puskesmaBg : AppColors.posyanduBg;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: AppColors.border.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      isInduk
                          ? Icons.local_hospital_rounded
                          : Icons.medical_services_rounded,
                      color: badgeColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            faskes.jenis,
                            style: AppTypography.labelSmall.copyWith(
                              color: badgeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          faskes.nama,
                          style: AppTypography.headlineSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.divider, height: 1),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.textHint,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      faskes.alamat,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
              if (faskes.kelurahan.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.maps_home_work_outlined,
                      color: AppColors.textHint,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Desa/Kel: ${faskes.kelurahan}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _launchMaps(context, faskes.mapsUrl),
                child: Container(
                  width: double.infinity,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.map_rounded,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Petunjuk Arah (Maps)',
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
