import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/models/kpsp_result_model.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final childrenAsync = ref.watch(childrenProvider);
    final selectedChildId = ref.watch(selectedChildProvider);

    // Check if user data is null ONLY when not loading (to avoid logout during fetch)
    currentUserAsync.when(
      data: (user) {
        if (user == null) {
          // Data fetched but user is null = document doesn't exist
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            debugPrint('🔴 [Dashboard] User data is null, logging out');
            await ref.read(authNotifierProvider.notifier).logout();
            if (mounted) context.go(Routes.welcome);
          });
        }
      },
      loading: () {
        // Still loading - don't logout
        debugPrint('🔵 [Dashboard] User data loading...');
      },
      error: (error, stack) {
        // Error fetching - logout for safety
        debugPrint('🔴 [Dashboard] Error fetching user: $error');
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await ref.read(authNotifierProvider.notifier).logout();
          if (mounted) context.go(Routes.welcome);
        });
      },
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                  color: AppColors.primaryContainer,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                'Growmon',
                style: AppTypography.headlineLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: Color(0xFF9E9E9E),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              ),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFCE4EC)),
        ),
      ),
      body: childrenAsync.when(
        loading:
            () => const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonCard(height: 400),
            ),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (children) {
          final hasChild = children.isNotEmpty;

          if (hasChild && selectedChildId == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ref.read(selectedChildProvider.notifier).state =
                    children.first.id;
              }
            });
          }

          final activeChildId =
              selectedChildId ?? (hasChild ? children.first.id : null);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                currentUserAsync.when(
                  data: (user) => _buildWelcome(user?.fullName ?? 'Ibu'),
                  loading: () => const SkeletonCard(height: 60),
                  error: (_, __) => _buildWelcome('Ibu'),
                ),
                const SizedBox(height: AppSpacing.xl),

                _buildChildSelector(children, activeChildId),
                const SizedBox(height: AppSpacing.xl),

                if (activeChildId != null)
                  ..._buildChildContent(activeChildId)
                else ...[
                  const SizedBox(height: 40),
                  const Center(
                    child: Text('Belum ada data anak. Silahkan tambah anak.'),
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),
                _buildMenuSection(),
                const SizedBox(height: AppSpacing.huge),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.beranda),
    );
  }

  Widget _buildWelcome(String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, $name! 👋',
          style: AppTypography.headlineLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Pantau si kecil hari ini.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildChildSelector(List<ChildModel> children, String? activeId) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...children.map((child) {
            final sel = child.id == activeId;
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: GestureDetector(
                onTap: () {
                  ref.read(selectedChildProvider.notifier).state = child.id;
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(
                      color: sel ? AppColors.primary : AppColors.border,
                    ),
                    boxShadow:
                        sel
                            ? [
                              BoxShadow(
                                color: AppColors.primary.withValues(
                                  alpha: 0.25,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                            : null,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              sel
                                  ? Colors.white.withValues(alpha: 0.3)
                                  : AppColors.primaryContainer,
                          border: Border.all(
                            color:
                                sel
                                    ? Colors.white.withValues(alpha: 0.5)
                                    : AppColors.border,
                          ),
                        ),
                        child:
                            child.photoUrl != null && child.photoUrl!.isNotEmpty
                                ? ClipOval(
                                  child: Image.network(
                                    child.photoUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (_, __, ___) => Icon(
                                          Icons.child_care_rounded,
                                          size: 13,
                                          color:
                                              sel
                                                  ? Colors.white
                                                  : AppColors.primary,
                                        ),
                                  ),
                                )
                                : Icon(
                                  Icons.child_care_rounded,
                                  size: 13,
                                  color: sel ? Colors.white : AppColors.primary,
                                ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        child.name,
                        style: AppTypography.labelMedium.copyWith(
                          color: sel ? Colors.white : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          GestureDetector(
            onTap: () => context.push(Routes.childForm),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border,
                  width: 1.5,
                  style: BorderStyle.solid,
                ),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildChildContent(String childId) {
    final summaryAsync = ref.watch(dashboardSummaryProvider(childId));
    final kpspAsync = ref.watch(kpspResultProvider(childId));

    return [
      summaryAsync.when(
        data: (summary) {
          if (summary == null) return const SizedBox();
          final child = summary['child'] as ChildModel;
          final hasRecord = summary['hasRecord'] as bool;
          final status = summary['weightStatus'] as String?;
          final latest = hasRecord ? summary['latest'] : null;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildActiveChildCard(child, status ?? 'MENUNGGU PENGUKURAN'),
              const SizedBox(height: AppSpacing.xl),
              if (hasRecord) _buildSummaryCards(latest, kpspAsync),
            ],
          );
        },
        loading: () => const SkeletonCard(height: 100),
        error: (error, _) => Text('Error: $error'),
      ),
    ];
  }

  Widget _buildActiveChildCard(ChildModel child, String statusLabel) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: SizedBox(
              width: 72,
              height: 72,
              child: child.photoUrl != null && child.photoUrl!.isNotEmpty
                  ? Image.network(
                      child.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => _childPhotoPlaceholder(),
                      loadingBuilder: (ctx, widget, event) {
                        if (event == null) return widget;
                        return _childPhotoPlaceholder();
                      },
                    )
                  : _childPhotoPlaceholder(),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Baby ${child.name}',
                  style: AppTypography.headlineMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 12,
                      color: AppColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${child.ageMonths} Bulan',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      statusLabel == 'MENUNGGU PENGUKURAN'
                          ? Icons.info_outline
                          : Icons.verified_rounded,
                      size: 12,
                      color:
                          statusLabel == 'MENUNGGU PENGUKURAN'
                              ? AppColors.warning
                              : AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'STATUS: $statusLabel',
                        style: AppTypography.labelSmall.copyWith(
                          color:
                              statusLabel == 'MENUNGGU PENGUKURAN'
                                  ? AppColors.warning
                                  : AppColors.success,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => context.push(Routes.editChildWithId(child.id)),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    color: AppColors.primary,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              GestureDetector(
                onTap: () => _confirmDeleteChild(child),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _childPhotoPlaceholder() {
    return Container(
      color: AppColors.surfaceAlt,
      child: const Icon(
        Icons.child_care_rounded,
        color: AppColors.primary,
        size: 36,
      ),
    );
  }

  Future<void> _confirmDeleteChild(ChildModel child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: Text(
          'Hapus Data Anak?',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Data "${child.name}" akan dihapus. Tindakan ini tidak dapat dibatalkan.',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final uid = ref.read(authStateProvider).asData?.value?.uid;
    if (uid == null) return;

    final success = await ref
        .read(childNotifierProvider.notifier)
        .deleteChild(uid, child.id);

    if (!mounted) return;

    if (success) {
      final selectedId = ref.read(selectedChildProvider);
      if (selectedId == child.id) {
        ref.read(selectedChildProvider.notifier).state = null;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data "${child.name}" berhasil dihapus'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Gagal menghapus data anak. Coba lagi.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    }
  }

  Widget _buildSummaryCards(
    dynamic latest,
    AsyncValue<KpspResultModel?> kpspAsync,
  ) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.monitor_weight_outlined,
            iconColor: AppColors.primary,
            badgeLabel: 'TERBARU',
            badgeColor: AppColors.success,
            metricLabel: 'Berat Badan',
            metricValue: '${latest?.weightKg ?? 0} kg',
            sparklineColor: AppColors.warning,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: kpspAsync.when(
            data: (kpsp) {
              final score = kpsp?.score ?? 0;
              final status = kpsp?.interpretation.label ?? 'BELUM ISI';
              return _SummaryCard(
                icon: Icons.psychology_outlined,
                iconColor: AppColors.secondary,
                badgeLabel: status,
                badgeColor: AppColors.secondary,
                metricLabel: 'KPSP Score',
                metricValue: kpsp != null ? '$score/10' : '-',
                sparklineColor: AppColors.secondary,
              );
            },
            loading: () => const SkeletonCard(height: 140),
            error: (_, __) => const SizedBox(),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuSection() {
    final selectedChildId = ref.watch(selectedChildProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LAYANAN UTAMA',
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.05,
          children: [
            _MenuCard(
              icon: Icons.edit_note_rounded,
              label: 'Input Data',
              onTap: () {
                if (selectedChildId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Silakan pilih atau tambah anak terlebih dahulu',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                context.push(Routes.growthInput);
              },
            ),
            _MenuCard(
              icon: Icons.legend_toggle_rounded,
              label: 'Grafik Tumbuh',
              onTap: () {
                if (selectedChildId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Silakan pilih atau tambah anak terlebih dahulu',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                context.push(Routes.growthChart);
              },
            ),
            _MenuCard(
              icon: Icons.fact_check_outlined,
              label: 'Isi KPSP',
              onTap: () {
                if (selectedChildId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Silakan pilih atau tambah anak terlebih dahulu',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                context.push(Routes.kpsp);
              },
            ),
            _MenuCard(
              icon: Icons.tips_and_updates_outlined,
              label: 'Hasil & Saran',
              onTap: () {
                if (selectedChildId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Silakan pilih atau tambah anak terlebih dahulu',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }
                context.push(Routes.result);
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String badgeLabel;
  final Color badgeColor;
  final String metricLabel;
  final String metricValue;
  final Color sparklineColor;

  const _SummaryCard({
    required this.icon,
    required this.iconColor,
    required this.badgeLabel,
    required this.badgeColor,
    required this.metricLabel,
    required this.metricValue,
    required this.sparklineColor,
  });

  @override
  Widget build(BuildContext context) {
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      badgeLabel,
                      style: AppTypography.labelSmall.copyWith(
                        color: badgeColor,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            metricLabel.toUpperCase(),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textHint,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metricValue,
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 32,
            child: CustomPaint(
              painter: _SparklinePainter(color: sparklineColor),
              size: const Size(double.infinity, 32),
            ),
          ),
        ],
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final Color color;
  const _SparklinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    final points = [
      Offset(0, size.height * 0.83),
      Offset(size.width * 0.2, size.height * 0.67),
      Offset(size.width * 0.4, size.height * 0.73),
      Offset(size.width * 0.6, size.height * 0.5),
      Offset(size.width * 0.8, size.height * 0.33),
      Offset(size.width, size.height * 0.4),
    ];

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      final cp = Offset(
        (points[i - 1].dx + points[i].dx) / 2,
        (points[i - 1].dy + points[i].dy) / 2,
      );
      path.quadraticBezierTo(points[i - 1].dx, points[i - 1].dy, cp.dx, cp.dy);
    }
    path.lineTo(points.last.dx, points.last.dy);
    canvas.drawPath(path, paint);

    canvas.drawCircle(points.last, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.color != color;
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Icon(icon, color: AppColors.primary, size: 28),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
