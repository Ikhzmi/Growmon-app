import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../widgets/header/sliver_profile_header.dart';
import '../widgets/cards/section_label.dart';
import '../widgets/cards/info_card.dart';
import '../widgets/cards/sosial_ekonomi_card.dart';
import '../widgets/cards/ekon_mini_card.dart';
import '../widgets/cards/akun_card.dart';
import '../widgets/common/rounded_card.dart';
import '../widgets/common/info_row.dart';
import '../widgets/common/card_divider.dart';
import '../widgets/common/logout_button.dart';
import '../widgets/common/tips_card.dart';
import '../widgets/dialogs/confirm_dialog.dart';
import '../widgets/dialogs/delete_with_password_dialog.dart';
import '../widgets/states/error_view.dart';
import '../widgets/states/profile_skeleton.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUserAsync = ref.watch(currentUserProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) context.go(Routes.dashboard);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F0F5),
        body: currentUserAsync.when(
          loading: () => const ProfileSkeleton(),
          error: (error, _) => ErrorView(error: error.toString()),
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
                SliverProfileHeader(
                  fullName: user.fullName,
                  photoUrl: user.photoUrl,
                  onEdit: () => context.push(Routes.editProfile),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: AppSpacing.xl),
                      SectionLabel(
                        icon: Icons.person_outline_rounded,
                        label: 'Informasi Pribadi',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      InfoCard(
                        fullName: user.fullName,
                        phone: user.phone,
                        email: ref.read(authRepositoryProvider).getCurrentUserEmail() ?? '',
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SectionLabel(
                        icon: Icons.analytics_outlined,
                        label: 'Data Sosial Ekonomi',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SosialEkonomiCard(
                        education: user.education,
                        occupation: user.occupation,
                        incomeRange: user.incomeRange,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SectionLabel(
                        icon: Icons.settings_outlined,
                        label: 'Pengaturan Akun',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AkunCard(
                        context: context,
                        onDeleteAccount: () => _showDeleteAccountDialog(context, ref),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      SectionLabel(
                        icon: Icons.info_outline_rounded,
                        label: 'Informasi Aplikasi',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      RoundedCard(
                        children: [
                          InfoRow(
                            iconBg: const Color(0xFFE0F2EF),
                            iconColor: const Color(0xFF006B5F),
                            icon: Icons.info_outline_rounded,
                            label: 'Aplikasi',
                            value: 'Tentang Aplikasi',
                            onTap: () => context.push(Routes.aboutApp),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      LogoutButton(
                        onTap: () => _showLogoutDialog(context, ref),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const TipsCard(),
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

  static void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder:
          (_) => ConfirmDialog(
            icon: Icons.logout_rounded,
            iconColor: const Color(0xFF880E4F),
            title: 'Keluar?',
            message: 'Anda akan keluar dari akun ini.',
            confirmLabel: 'Keluar',
            confirmColor: const Color(0xFF880E4F),
            onConfirm: () async {
              Navigator.pop(context);
              await ref.read(authNotifierProvider.notifier).logout();
              if (context.mounted) context.go(Routes.welcome);
            },
          ),
    );
  }

  static void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    final isGoogle = ref.read(authNotifierProvider.notifier).isGoogleUser;

    if (isGoogle) {
      showDialog(
        context: context,
        builder:
            (_) => ConfirmDialog(
              icon: Icons.delete_forever_rounded,
              iconColor: const Color(0xFF880E4F),
              title: 'Hapus Akun?',
              message:
                  'Semua data Anda termasuk data anak, riwayat pertumbuhan, dan hasil KPSP akan dihapus permanen. Anda perlu login ulang dengan Google untuk konfirmasi.',
              confirmLabel: 'Lanjutkan',
              confirmColor: const Color(0xFF880E4F),
              onConfirm: () async {
                Navigator.pop(context);
                await _executeDeleteAccount(context, ref, password: null);
              },
            ),
      );
    } else {
      showDialog(
        context: context,
        builder:
            (_) => DeleteWithPasswordDialog(
              onConfirm: (password) async {
                await ref
                    .read(authNotifierProvider.notifier)
                    .reauthenticateAndDeleteAccount(password: password);
                if (context.mounted) {
                  context.go(Routes.welcome);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Akun berhasil dihapus'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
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
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      await ref
          .read(authNotifierProvider.notifier)
          .reauthenticateAndDeleteAccount(password: password);
      if (context.mounted) {
        Navigator.pop(context);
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
        Navigator.pop(context);
        String msg = 'Gagal menghapus akun';
        if (e.toString().contains('wrong-password') ||
            e.toString().contains('invalid-credential')) {
          msg = 'Password salah. Silakan coba lagi.';
        } else if (e.toString().contains('too-many-requests')) {
          msg = 'Terlalu banyak percobaan. Coba lagi nanti.';
        } else if (e.toString().contains('dibatalkan')) {
          msg = 'Penghapusan dibatalkan.';
        } else {
          msg = 'Gagal menghapus akun. Silakan coba lagi.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
      }
    }
  }
}

