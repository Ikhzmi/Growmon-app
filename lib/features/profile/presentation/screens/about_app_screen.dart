import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F0F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.go(Routes.profile),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          'Tentang Aplikasi',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ), //
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFCE4EC)),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo & App Name Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF0D8E8)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/images/icon.png',
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) => const Icon(
                                Icons.child_care_rounded,
                                size: 48,
                                color: Colors.white,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Growmon',
                      style: AppTypography.displaySmall.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Versi 1.0.0',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textHint,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFFAF0F5), thickness: 1),
                    const SizedBox(height: 12),
                    Text(
                      'Growmon adalah aplikasi mobile cerdas yang dirancang khusus untuk mendampingi orang tua dalam memantau pertumbuhan dan perkembangan anak usia 0–24 bulan secara optimal berdasarkan standar WHO.',
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Features Title
              _buildSectionTitle(Icons.stars_rounded, 'Fitur Utama'),
              const SizedBox(height: 10),

              // Feature Cards
              _buildFeatureCard(
                icon: Icons.analytics_outlined,
                iconColor: const Color(0xFF1976D2),
                iconBg: const Color(0xFFE3F2FD),
                title: 'Antropometri Standard WHO',
                description:
                    'Menghitung Z-Score antropometri secara akurat untuk kategori BB/U, PB/U, dan BB/PB berdasarkan parameter standar WHO.',
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.psychology_outlined,
                iconColor: const Color(0xFF8E24AA),
                iconBg: const Color(0xFFF3E5F5),
                title: 'Skrining KPSP',
                description:
                    'Mengevaluasi tumbuh kembang balita secara periodik menggunakan instrumen resmi Kuesioner Pra Skrining Perkembangan (KPSP).',
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.restaurant_menu_rounded,
                iconColor: const Color(0xFF388E3C),
                iconBg: const Color(0xFFE8F5E9),
                title: 'Panduan Gizi & MPASI',
                description:
                    'Menghadirkan rekomendasi menu makanan sehat bergizi seimbang dan stimulasi harian sesuai dengan umur serta profil perkembangan anak.',
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.wifi_off_rounded,
                iconColor: const Color(0xFFE65100),
                iconBg: const Color(0xFFFFF3E0),
                title: 'Dukungan Mode Offline',
                description:
                    'Tetap dapat menginput data pertumbuhan dan melakukan tes KPSP tanpa jaringan internet. Sinkronisasi data otomatis saat online kembali.',
              ),
              const SizedBox(height: 20),

              // Research Team Title
              _buildSectionTitle(Icons.people_outline_rounded, 'Tim Peneliti'),
              const SizedBox(height: 10),

              // Research Team Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF0D8E8)),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildResearcherRow(
                      name: 'Sukaisi, S.SiT, M.Biomed',
                      role: 'Ketua Peneliti',
                      icon: Icons.person_rounded,
                      color: AppColors.primary,
                      bg: const Color(0xFFFCE4EC),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFFAF0F5), thickness: 1),
                    ),
                    _buildResearcherRow(
                      name: 'Zuraidah, S.SiT, M.Kes',
                      role: 'Anggota Peneliti',
                      icon: Icons.person_outline_rounded,
                      color: const Color(0xFF006B5F),
                      bg: const Color(0xFFE0F2EF),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFFAF0F5), thickness: 1),
                    ),
                    _buildResearcherRow(
                      name: 'Alfrianne, SST, MKM',
                      role: 'Anggota Peneliti',
                      icon: Icons.person_outline_rounded,
                      color: const Color(0xFF006B5F),
                      bg: const Color(0xFFE0F2EF),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Institutional Sponsors (Bottom logos)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFCE4EC)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _LogoItem(
                          assetPath: 'assets/images/logokemkes.png',
                          height: 42,
                        ),
                        _LogoItem(
                          assetPath: 'assets/images/polkes.png',
                          height: 100,
                        ),
                      ],
                    ),
                    Text(
                      'Aplikasi ini dikembangkan dalam rangka:',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Penelitian Hibah Kementerian Kesehatan RI ©2026',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            color: const Color(0xFFB06090),
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0D8E8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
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
                const SizedBox(height: 6),
                Text(
                  description,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResearcherRow({
    required String name,
    required String role,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                role,
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textHint,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LogoItem extends StatelessWidget {
  final String assetPath;
  final double height;

  const _LogoItem({required this.assetPath, required this.height});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      height: height,
      fit: BoxFit.contain,
      errorBuilder:
          (context, error, stackTrace) => Container(
            height: height,
            width: height,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.local_hospital_outlined,
              size: 20,
              color: Color(0xFFAD2B57),
            ),
          ),
    );
  }
}
