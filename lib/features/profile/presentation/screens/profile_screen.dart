import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          context.go(Routes.dashboard);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          shadowColor: const Color(0x1AF06292),
          surfaceTintColor: Colors.white,
          automaticallyImplyLeading: false,
          title: Text(
            'Profil Bunda',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () => context.push(Routes.parentForm),
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              tooltip: 'Edit Profil',
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: AppColors.border),
          ),
        ),
        body: currentUserAsync.when(
          loading: () => const _ProfileSkeleton(),
          error:
              (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Gagal memuat profil',
                        style: AppTypography.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error.toString(),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          data: (user) {
            if (user == null) {
              return Center(
                child: Text(
                  'Data profil tidak ditemukan.',
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileHeader(user.fullName, user.photoUrl),
                  const SizedBox(height: AppSpacing.xl),
                  _buildInfoPribadi(
                    context,
                    fullName: user.fullName,
                    phone: user.phone,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _buildSosialEkonomi(
                    education: user.education,
                    occupation: user.occupation,
                    incomeRange: user.incomeRange,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _buildPengaturanAkun(context, ref),
                  const SizedBox(height: AppSpacing.xxxl),
                  _buildTipsCard(),
                  const SizedBox(height: AppSpacing.huge),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.profil),
      ),
    );
  }

  // ── Profile Header ────────────────────────────────────────────────────────────
  Widget _buildProfileHeader(String fullName, String? photoUrl) {
    return Column(
      children: [
        Center(
          child: Stack(
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  color: AppColors.surfaceAlt,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1AAD2B57),
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child:
                    photoUrl != null && photoUrl.isNotEmpty
                        ? ClipOval(
                          child: Image.network(
                            photoUrl,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => const CircleAvatar(
                                  backgroundColor: AppColors.primaryContainer,
                                  child: Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primary,
                                    size: 52,
                                  ),
                                ),
                          ),
                        )
                        : const CircleAvatar(
                          backgroundColor: AppColors.primaryContainer,
                          child: Icon(
                            Icons.person_rounded,
                            color: AppColors.primary,
                            size: 52,
                          ),
                        ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: Column(
            children: [
              Text(
                'Bunda ${fullName.isEmpty ? "-" : fullName}',
                style: AppTypography.displayMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.secondary,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Bunda Siaga',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Info Pribadi ──────────────────────────────────────────────────────────────
  Widget _buildInfoPribadi(
    BuildContext context, {
    required String fullName,
    required String phone,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionTitle(Icons.person_outline_rounded, 'Informasi Pribadi'),
            TextButton.icon(
              onPressed: () => context.push(Routes.editProfile),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit'),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0DAD2B57),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                // Nama Lengkap - 60% width
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NAMA LENGKAP',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textHint,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        fullName.isEmpty ? '-' : fullName,
                        style: AppTypography.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                // Vertical Divider
                Container(width: 1, height: 48, color: AppColors.divider),
                const SizedBox(width: AppSpacing.lg),
                // No. HP - 40% width
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NO. HP',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textHint,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        phone.isEmpty ? '-' : phone,
                        style: AppTypography.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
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
        ),
      ],
    );
  }

  // ── Sosial Ekonomi ────────────────────────────────────────────────────────────
  Widget _buildSosialEkonomi({
    String? education,
    String? occupation,
    String? incomeRange,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(Icons.analytics_outlined, 'Data Sosial Ekonomi'),
        const SizedBox(height: AppSpacing.md),
        Column(
          children: [
            // Pendidikan — full width
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PENDIDIKAN TERAKHIR',
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textHint,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Icon(
                        Icons.school_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        education ?? '-',
                        style: AppTypography.headlineSmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Pekerjaan + Penghasilan — 2 kolom
            Row(
              children: [
                Expanded(
                  child: _ekonCard(
                    icon: Icons.work_outline_rounded,
                    label: 'PEKERJAAN',
                    value: occupation ?? '-',
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _ekonCard(
                    icon: Icons.payments_outlined,
                    label: 'PENGHASILAN',
                    value: incomeRange ?? '-',
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _ekonCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textHint,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 18),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  value,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Pengaturan Akun ───────────────────────────────────────────────────────────
  Widget _buildPengaturanAkun(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(Icons.lock_open_rounded, 'Pengaturan Akun'),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0DAD2B57),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Ubah kata sandi
              _settingRow(
                icon: Icons.password_rounded,
                iconBg: AppColors.surfaceAlt,
                iconColor: AppColors.textSecondary,
                label: 'Ubah Kata Sandi',
                labelColor: AppColors.textPrimary,
                onTap: () => context.push(Routes.resetPassword),
              ),
              const Divider(
                height: 1,
                color: AppColors.divider,
                indent: 16,
                endIndent: 16,
              ),
              // Developer Mode
              _settingRow(
                icon: Icons.developer_mode_rounded,
                iconBg: const Color(0xFFE3F2FD),
                iconColor: const Color(0xFF1976D2),
                label: 'Developer Mode',
                labelColor: AppColors.textPrimary,
                onTap: () => context.push(Routes.devMode),
              ),
              const Divider(
                height: 1,
                color: AppColors.divider,
                indent: 16,
                endIndent: 16,
              ),
              // Hapus Akun
              _settingRow(
                icon: Icons.delete_forever_rounded,
                iconBg: const Color(0xFFFFEBEE),
                iconColor: const Color(0xFFC62828),
                label: 'Hapus Akun',
                labelColor: const Color(0xFFC62828),
                labelBold: true,
                onTap: () => _showDeleteAccountDialog(context, ref),
              ),
              const Divider(
                height: 1,
                color: AppColors.divider,
                indent: 16,
                endIndent: 16,
              ),
              // Keluar (Paling Bawah)
              _settingRow(
                icon: Icons.logout_rounded,
                iconBg: const Color(0xFFFFDAD6),
                iconColor: AppColors.error,
                label: 'Keluar',
                labelColor: AppColors.error,
                labelBold: true,
                onTap: () => _showLogoutDialog(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required Color labelColor,
    bool labelBold = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        color: Colors.transparent,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppTypography.bodyMedium.copyWith(
                  color: labelColor,
                  fontWeight: labelBold ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color:
                  labelColor == AppColors.error
                      ? AppColors.error
                      : AppColors.textHint,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            title: Text(
              'Keluar?',
              style: AppTypography.headlineMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            content: Text(
              'Anda akan keluar dari akun ini.',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            actions: [
              // Batal button
              SizedBox(
                width: 100,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  child: Text(
                    'Batal',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Keluar button
              SizedBox(
                width: 100,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    // ✅ Panggil auth notifier untuk logout yang benar
                    await ref.read(authNotifierProvider.notifier).logout();
                    if (context.mounted) {
                      context.go(Routes.login);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  child: Text(
                    'Keluar',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            title: Row(
              children: [
                const Icon(Icons.warning_rounded, color: Color(0xFFC62828)),
                const SizedBox(width: 8),
                Text(
                  'Hapus Akun?',
                  style: AppTypography.headlineMedium.copyWith(
                    color: const Color(0xFFC62828),
                  ),
                ),
              ],
            ),
            content: Text(
              'Semua data Anda termasuk data anak, riwayat pertumbuhan, dan hasil KPSP akan dihapus permanen. Tindakan ini tidak dapat dibatalkan!',
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            actions: [
              // Batal button
              SizedBox(
                width: 100,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  child: Text(
                    'Batal',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Hapus Akun button
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    // Show loading
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder:
                          (_) =>
                              const Center(child: CircularProgressIndicator()),
                    );

                    try {
                      await ref
                          .read(authNotifierProvider.notifier)
                          .deleteAccount();
                      if (context.mounted) {
                        Navigator.pop(context); // Close loading
                        context.go(Routes.welcome);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Akun berhasil dihapus'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        Navigator.pop(context); // Close loading
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal menghapus akun: $e'),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                  child: Text(
                    'Hapus Akun',
                    style: AppTypography.labelLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  // ── Tips Card ─────────────────────────────────────────────────────────────────
  Widget _buildTipsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF06292), Color(0xFFAD2B57)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33AD2B57),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -16,
            bottom: -16,
            child: Opacity(
              opacity: 0.2,
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 96,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tips Keamanan',
                style: AppTypography.headlineSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Jangan pernah membagikan data pertumbuhan anak Anda kepada pihak yang tidak dikenal di luar aplikasi.',
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Helper ────────────────────────────────────────────────────────────────────
  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: AppSpacing.sm),
        Text(
          title,
          style: AppTypography.headlineSmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

// ── Skeleton Loading ──────────────────────────────────────────────────────────
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        children: const [
          Center(child: SkeletonAvatar(size: 112)),
          SizedBox(height: 16),
          SkeletonText(width: 180),
          SizedBox(height: 32),
          SkeletonCard(height: 120),
          SizedBox(height: 20),
          SkeletonCard(height: 140),
          SizedBox(height: 20),
          SkeletonCard(height: 100),
        ],
      ),
    );
  }
}
