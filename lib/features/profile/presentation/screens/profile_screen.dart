import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  // ── Gradient header ───────────────────────────────────────────────────────────
  static const _headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC2185B), Color(0xFFE91E8C), Color(0xFFF06292)],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.dashboard);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F0F5),
        body: currentUserAsync.when(
          loading: () => const _ProfileSkeleton(),
          error: (error, _) => _ErrorView(error: error.toString()),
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
            return CustomScrollView(
              slivers: [
                _SliverProfileHeader(
                  fullName: user.fullName,
                  photoUrl: user.photoUrl,
                  onEdit: () => context.push(Routes.editProfile),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: AppSpacing.xl),
                      _SectionLabel(
                        icon: Icons.person_outline_rounded,
                        label: 'Informasi Pribadi',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _InfoCard(fullName: user.fullName, phone: user.phone),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionLabel(
                        icon: Icons.analytics_outlined,
                        label: 'Data Sosial Ekonomi',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _SosialEkonomiCard(
                        education: user.education,
                        occupation: user.occupation,
                        incomeRange: user.incomeRange,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionLabel(
                        icon: Icons.settings_outlined,
                        label: 'Pengaturan Akun',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _AkunCard(context: context, ref: ref),
                      const SizedBox(height: AppSpacing.xl),
                      _LogoutButton(
                        onTap: () => _showLogoutDialog(context, ref),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const _TipsCard(),
                      const SizedBox(height: AppSpacing.huge),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.profil),
      ),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────────
  static void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder:
          (_) => _ConfirmDialog(
            icon: Icons.logout_rounded,
            iconColor: AppColors.error,
            title: 'Keluar?',
            message: 'Anda akan keluar dari akun ini.',
            confirmLabel: 'Keluar',
            confirmColor: AppColors.error,
            onConfirm: () async {
              Navigator.pop(context);
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) context.go(Routes.login);
            },
          ),
    );
  }

  static void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    final user = FirebaseAuth.instance.currentUser;
    final isGoogle =
        user?.providerData.any((p) => p.providerId == 'google.com') ?? false;

    if (isGoogle) {
      // Untuk user Google — tampilkan konfirmasi biasa, reauth via Google sheet
      showDialog(
        context: context,
        builder:
            (_) => _ConfirmDialog(
              icon: Icons.delete_forever_rounded,
              iconColor: const Color(0xFFC62828),
              title: 'Hapus Akun?',
              message:
                  'Semua data Anda termasuk data anak, riwayat pertumbuhan, dan hasil KPSP akan dihapus permanen. Anda perlu login ulang dengan Google untuk konfirmasi.',
              confirmLabel: 'Lanjutkan',
              confirmColor: const Color(0xFFC62828),
              onConfirm: () async {
                Navigator.pop(context);
                await _executeDeleteAccount(context, ref, password: null);
              },
            ),
      );
    } else {
      // Untuk user email/password — tampilkan dialog input password
      showDialog(
        context: context,
        builder: (_) => _DeleteWithPasswordDialog(
          onConfirm: (password) async {
            Navigator.pop(context);
            await _executeDeleteAccount(context, ref, password: password);
          },
        ),
      );
    }
  }

  /// Eksekusi hapus akun setelah konfirmasi
  static Future<void> _executeDeleteAccount(
    BuildContext context,
    WidgetRef ref, {
    required String? password,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => const Center(
            child: CircularProgressIndicator(),
          ),
    );
    try {
      await ref
          .read(authNotifierProvider.notifier)
          .reauthenticateAndDeleteAccount(password: password);
      if (context.mounted) {
        Navigator.pop(context); // tutup loading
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
        Navigator.pop(context); // tutup loading
        String msg = 'Gagal menghapus akun';
        if (e.toString().contains('wrong-password') ||
            e.toString().contains('invalid-credential')) {
          msg = 'Password salah. Silakan coba lagi.';
        } else if (e.toString().contains('too-many-requests')) {
          msg = 'Terlalu banyak percobaan. Coba lagi nanti.';
        } else if (e.toString().contains('dibatalkan')) {
          msg = 'Penghapusan dibatalkan.';
        } else {
          msg = 'Gagal: ${e.toString()}';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}

// ── Sliver Header ─────────────────────────────────────────────────────────────
class _SliverProfileHeader extends StatelessWidget {
  const _SliverProfileHeader({
    required this.fullName,
    required this.photoUrl,
    required this.onEdit,
  });

  final String fullName;
  final String? photoUrl;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      backgroundColor: const Color(0xFFC2185B),
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Stack(
          children: [
            // Gradient background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFC2185B),
                    Color(0xFFE91E8C),
                    Color(0xFFF06292),
                  ],
                ),
              ),
            ),
            // Decorative circles
            Positioned(
              top: -30,
              right: -30,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: 30,
              left: -20,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            // Content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48), // Space for appbar
                    // Avatar
                    Center(child: _ProfileAvatar(photoUrl: photoUrl, size: 88)),
                    const SizedBox(height: 12),
                    Text(
                      'Bunda ${fullName.isEmpty ? '-' : fullName}',
                      style: AppTypography.displayMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    _VerifiedBadge(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      title: Text(
        'Profil Bunda',
        style: AppTypography.headlineMedium.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        _IconButtonCircle(
          icon: Icons.edit_outlined,
          onTap: onEdit,
          tooltip: 'Edit Profil',
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

// ── Compact widgets ───────────────────────────────────────────────────────────
class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.photoUrl, required this.size});
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child:
            photoUrl != null && photoUrl!.isNotEmpty
                ? Image.network(
                  photoUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _avatarFallback(size),
                )
                : _avatarFallback(size),
      ),
    );
  }

  Widget _avatarFallback(double size) => Container(
    color: const Color(0xFFFCE4EC),
    child: Icon(
      Icons.person_rounded,
      color: const Color(0xFFC2185B),
      size: size * 0.55,
    ),
  );
}

class _VerifiedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified_rounded, color: Colors.white, size: 13),
          const SizedBox(width: 5),
          Text(
            'Bunda Siaga',
            style: AppTypography.labelMedium.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatChip(value: '3', label: 'Anak'),
        const SizedBox(width: 8),
        _StatChip(value: '12', label: 'Pemeriksaan'),
        const SizedBox(width: 8),
        _StatChip(value: '98%', label: 'Lengkap'),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC2185B).withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: AppTypography.headlineSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconButtonCircle extends StatelessWidget {
  const _IconButtonCircle({
    required this.icon,
    required this.onTap,
    this.tooltip,
  });
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

// ── Section Label ─────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 16),
        const SizedBox(width: 6),
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            color: const Color(0xFFB06090),
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ── Info Card ─────────────────────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.fullName, required this.phone});
  final String fullName;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return _RoundedCard(
      children: [
        _InfoRow(
          iconBg: const Color(0xFFFCE4EC),
          iconColor: const Color(0xFFC2185B),
          icon: Icons.badge_outlined,
          label: 'Nama Lengkap',
          value: fullName.isEmpty ? '-' : fullName,
        ),
        const _CardDivider(),
        _InfoRow(
          iconBg: const Color(0xFFF3E5F5),
          iconColor: const Color(0xFF8E24AA),
          icon: Icons.smartphone_rounded,
          label: 'No. HP',
          value: phone.isEmpty ? '-' : phone,
        ),
      ],
    );
  }
}

// ── Sosial Ekonomi Card ───────────────────────────────────────────────────────
class _SosialEkonomiCard extends StatelessWidget {
  const _SosialEkonomiCard({this.education, this.occupation, this.incomeRange});
  final String? education;
  final String? occupation;
  final String? incomeRange;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _RoundedCard(
          children: [
            _InfoRow(
              iconBg: const Color(0xFFE8F5E9),
              iconColor: const Color(0xFF388E3C),
              icon: Icons.school_rounded,
              label: 'Pendidikan Terakhir',
              value: education ?? '-',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _EkonMiniCard(
                icon: Icons.work_outline_rounded,
                label: 'Pekerjaan',
                value: occupation ?? '-',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _EkonMiniCard(
                icon: Icons.payments_outlined,
                label: 'Penghasilan',
                value: incomeRange ?? '-',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EkonMiniCard extends StatelessWidget {
  const _EkonMiniCard({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0D8E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: const Color(0xFFB06090),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  value,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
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
}

// ── Akun Card ─────────────────────────────────────────────────────────────────
class _AkunCard extends StatelessWidget {
  const _AkunCard({required this.context, required this.ref});
  final BuildContext context;
  final WidgetRef ref;

  @override
  Widget build(_) {
    return _RoundedCard(
      children: [
        _InfoRow(
          iconBg: const Color(0xFFE3F2FD),
          iconColor: const Color(0xFF1976D2),
          icon: Icons.lock_outline_rounded,
          label: 'Keamanan',
          value: 'Ubah Kata Sandi',
          onTap: () => context.push(Routes.resetPassword),
        ),
        const _CardDivider(),
        _InfoRow(
          iconBg: const Color(0xFFE8F5E9),
          iconColor: const Color(0xFF388E3C),
          icon: Icons.developer_mode_rounded,
          label: 'Developer',
          value: 'Developer Mode',
          onTap: () => context.push(Routes.devMode),
        ),
        const _CardDivider(),
        _InfoRow(
          iconBg: const Color(0xFFFFEBEE),
          iconColor: const Color(0xFFC62828),
          icon: Icons.delete_forever_rounded,
          label: 'Bahaya',
          value: 'Hapus Akun',
          valueColor: const Color(0xFFC62828),
          labelColor: const Color(0xFFC62828),
          onTap: () => ProfileScreen._showDeleteAccountDialog(context, ref),
        ),
      ],
    );
  }
}

// ── Logout Button ─────────────────────────────────────────────────────────────
class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F3),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFD0DA)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout_rounded,
              color: Color(0xFFC62828),
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'Keluar dari Akun',
              style: AppTypography.labelLarge.copyWith(
                color: const Color(0xFFC62828),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Tips Card ─────────────────────────────────────────────────────────────────
class _TipsCard extends StatelessWidget {
  const _TipsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE91E8C), Color(0xFFC2185B)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC2185B).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -12,
            bottom: -12,
            child: Opacity(
              opacity: 0.15,
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 80,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.security_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Tips Keamanan',
                    style: AppTypography.headlineSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Jangan pernah membagikan data pertumbuhan anak Anda kepada pihak yang tidak dikenal di luar aplikasi.',
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.6,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Shared primitives ─────────────────────────────────────────────────────────
class _RoundedCard extends StatelessWidget {
  const _RoundedCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0D8E8)),
      ),
      child: Column(children: children),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return const Divider(
      height: 1,
      thickness: 0.5,
      color: Color(0xFFFAF0F5),
      indent: 16,
      endIndent: 16,
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.iconBg,
    required this.iconColor,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.labelColor,
    this.onTap,
  });
  final Color iconBg;
  final Color iconColor;
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Color? labelColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(shape: BoxShape.circle, color: iconBg),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(
                      color: labelColor ?? const Color(0xFFB06090),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: AppTypography.bodyMedium.copyWith(
                      color: valueColor ?? AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: valueColor ?? const Color(0xFFD0A0B8),
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}

// ── Reusable confirm dialog ───────────────────────────────────────────────────
class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.confirmColor,
    required this.onConfirm,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final String confirmLabel;
  final Color confirmColor;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.12),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        SizedBox(
          width: 110,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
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
        const SizedBox(width: 8),
        SizedBox(
          width: 110,
          child: ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Text(
              confirmLabel,
              style: AppTypography.labelLarge.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Delete With Password Dialog ───────────────────────────────────────────────
class _DeleteWithPasswordDialog extends StatefulWidget {
  const _DeleteWithPasswordDialog({required this.onConfirm});
  final Future<void> Function(String password) onConfirm;

  @override
  State<_DeleteWithPasswordDialog> createState() =>
      _DeleteWithPasswordDialogState();
}

class _DeleteWithPasswordDialogState extends State<_DeleteWithPasswordDialog> {
  final _controller = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFC62828).withValues(alpha: 0.12),
            ),
            child: const Icon(
              Icons.delete_forever_rounded,
              color: Color(0xFFC62828),
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Hapus Akun?',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Masukkan password Anda untuk mengkonfirmasi penghapusan akun. Semua data akan dihapus permanen dan tidak dapat dikembalikan.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            obscureText: _obscure,
            enabled: !_loading,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Masukkan password Anda',
              errorText: _error,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        SizedBox(
          width: 100,
          child: TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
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
        const SizedBox(width: 8),
        SizedBox(
          width: 120,
          child: ElevatedButton(
            onPressed:
                _loading
                    ? null
                    : () async {
                      final password = _controller.text.trim();
                      if (password.isEmpty) {
                        setState(() => _error = 'Password tidak boleh kosong');
                        return;
                      }
                      setState(() => _loading = true);
                      await widget.onConfirm(password);
                    },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
              foregroundColor: Colors.white,
              disabledBackgroundColor: const Color(0xFFC62828).withValues(alpha: 0.5),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child:
                _loading
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                    : Text(
                      'Hapus Akun',
                      style: AppTypography.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
          ),
        ),
      ],
    );
  }
}

// ── Error View ────────────────────────────────────────────────────────────────
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    return Center(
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
            Text('Gagal memuat profil', style: AppTypography.headlineMedium),
            const SizedBox(height: 8),
            Text(
              error,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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
