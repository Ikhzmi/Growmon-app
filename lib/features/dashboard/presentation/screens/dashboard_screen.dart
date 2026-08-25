import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../widgets/common/blob.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/profile_incomplete_banner.dart';
import '../widgets/common/notification_permission_banner.dart';
import '../widgets/hero/hero_skeleton.dart';
import '../widgets/hero/body_skeleton.dart';
import '../widgets/children/children_list_section.dart';
import '../widgets/common/success_popup.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../../shared/models/child_model.dart';
import '../../../auth/presentation/providers/notification_provider.dart';
import '../../../../core/network/connectivity_service.dart';
import '../widgets/tips_hari_ini_card.dart';
import '../widgets/notification_permission_sheet.dart';
import '../../../../core/notifications/notification_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  bool _popupShown = false;
  Object? _lastProcessedExtra;
  bool _permissionSheetTriggered = false;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic);
  }

  Future<void> _maybeShowPermissionSheet() async {
    if (!mounted) return;
    if (ref.read(notificationPromptShownProvider)) return;
    final status = await NotificationService.instance.checkPermission();
    if (status == NotificationPermissionStatus.granted) return;
    if (!mounted) return;
    if (!context.mounted) return;

    ref.read(notificationPromptShownProvider.notifier).markShown();
    final requested = await NotificationPermissionSheet.show(context);
    if (requested == true) {
      await NotificationService.instance.requestPermission();
      ref.invalidate(notificationPermissionStatusProvider);
    }
  }

  void _checkForSuccessArgs(Object? extra) {
    if (_popupShown) return;
    if (extra != null && extra is Map<String, dynamic>) {
      final addedChildName = extra['addedChildName'] as String?;
      final profileCompleted = extra['profileCompleted'] as bool?;
      final deletedChildName = extra['deletedChildName'] as String?;
      if (addedChildName != null) {
        _popupShown = true;
        _showChildAddedSuccessPopup(addedChildName);
      } else if (profileCompleted == true) {
        _popupShown = true;
        _showProfileCompletedSuccessPopup();
      } else if (deletedChildName != null) {
        _popupShown = true;
        _showDeleteSuccessPopup(deletedChildName);
      }
    }
  }

  void _showChildAddedSuccessPopup(String childName) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => SuccessPopup(
            childName: childName,
            onDismiss: () {
              Navigator.pop(ctx);
              setState(() => _popupShown = false);
            },
          ),
    );
  }

  void _showProfileCompletedSuccessPopup() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => SuccessPopup(
            childName: '\u2728 Profil Lengkap!',
            title: 'Profil Lengkap!',
            subtitle: 'Data profil orang tua berhasil disimpan. Pantau tumbuh kembang si kecil sekarang!',
            icon: Icons.person_pin_rounded,
            onDismiss: () {
              Navigator.pop(ctx);
              setState(() => _popupShown = false);
            },
          ),
    );
  }

  void _showDeleteSuccessPopup(String childName) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => SuccessPopup(
            title: 'Data Dihapus!',
            message: '"$childName" telah berhasil dihapus dari daftar.',
            icon: Icons.delete_sweep_rounded,
            onDismiss: () {
              Navigator.pop(ctx);
              setState(() => _popupShown = false);
            },
          ),
    );
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extra = GoRouterState.of(context).extra;
    if (extra != _lastProcessedExtra) {
      _lastProcessedExtra = extra;
      if (extra != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _checkForSuccessArgs(extra);
          }
        });
      }
    }

    final currentUserAsync = ref.watch(currentUserProvider);
    final childrenAsync = ref.watch(childrenProvider);
    final selectedChildId = ref.watch(selectedChildProvider);

    ref.listen<String?>(selectedChildProvider, (previous, next) async {
      if (next != null) {
        final child = await ref.read(childDetailProvider(next).future);
        if (child != null) {
          final immunizations = <Map<String, dynamic>>[];
          for (final immName in child.immunizations) {
            immunizations.add({
              'name': immName,
              'date':
                  child.birthDate
                      .add(const Duration(days: 90))
                      .toIso8601String(),
            });
          }
          ref
              .read(notificationSchedulerProvider)
              .rescheduleForChild(
                childId: child.id,
                childName: child.name,
                birthDate: child.birthDate,
                immunizations: immunizations,
              );
        }
      }
    });

    currentUserAsync.when(
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await ref.read(authNotifierProvider.notifier).logout();
            if (mounted) context.go(Routes.welcome);
          });
        }
      },
      loading: () {},
      error: (e, s) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await ref.read(authNotifierProvider.notifier).logout();
          if (mounted) context.go(Routes.welcome);
        });
      },
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(),
        body: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: Colors.white,
          edgeOffset: MediaQuery.of(context).padding.top + kToolbarHeight,
          onRefresh: () async {
            await ConnectivityService.instance.checkConnectionRealtime();
            ref.invalidate(currentUserProvider);
            ref.invalidate(childrenProvider);
            ref.invalidate(unreadCountProvider);
            if (selectedChildId != null) {
              ref.invalidate(latestGrowthProvider(selectedChildId));
              ref.invalidate(growthHistoryProvider(selectedChildId));
              ref.invalidate(dashboardSummaryProvider(selectedChildId));
            }
            try {
              await Future.wait([
                ref.read(currentUserProvider.future),
                ref.read(childrenProvider.future),
              ]);
            } catch (_) {}
          },
          child: childrenAsync.when(
            loading: () => const BodySkeleton(showHero: true),
            error:
                (e, _) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  child: Container(
                    height: MediaQuery.of(context).size.height - 150,
                    alignment: Alignment.center,
                    child: Text('Error: $e'),
                  ),
                ),
            data: (children) {
              // Tampilkan bottom sheet SETELAH data dimuat — muncul terlepas dari punya anak atau belum
              if (!_permissionSheetTriggered) {
                // Cek apakah izin sudah granted — kalau sudah, jangan tanyakan lagi
                final status =
                    ref
                        .read(notificationPermissionStatusProvider)
                        .valueOrNull;
                if (status == NotificationPermissionStatus.granted) {
                  _permissionSheetTriggered = true;
                  return _buildDashboardBody(children, selectedChildId);
                }
                _permissionSheetTriggered = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _maybeShowPermissionSheet();
                });
              }
              return _buildDashboardBody(children, selectedChildId);
            },
          ),
        ),
        bottomNavigationBar: const AppBottomNav(
          activeTab: BottomNavTab.beranda,
        ),
      ),
    );
  }

  Widget _buildDashboardBody(
    List<ChildModel> children,
    String? selectedChildId,
  ) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final hasChild = children.isNotEmpty;

    if (hasChild && selectedChildId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(selectedChildProvider.notifier).state = children.first.id;
        }
      });
    }

    return FadeTransition(
      opacity: _fadeAnim,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: currentUserAsync.when(
              data: (user) => _HeroSection(name: user?.fullName ?? 'Bunda'),
              loading: () => const HeroSkeleton(),
              error: (e, s) => _HeroSection(name: 'Bunda'),
            ),
          ),

          SliverToBoxAdapter(
            child: currentUserAsync.when(
              data: (user) {
                if (user != null && !user.isProfileComplete) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    child: ProfileIncompleteBanner(
                      onComplete: () => context.push(Routes.completeProfile),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
              loading: () => const SizedBox.shrink(),
              error: (e, s) => const SizedBox.shrink(),
            ),
          ),

          const SliverToBoxAdapter(
            child: NotificationPermissionBanner(),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              120,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                ChildrenListSection(
                  children: children,
                  onChildTap: (childId) {
                    ref.read(selectedChildProvider.notifier).state = childId;
                    context.push(Routes.childDashboard(childId));
                  },
                  onEdit: (id) => context.push(Routes.editChildWithId(id)),
                  onDelete: _confirmDeleteChild,
                  onAddChild: () {
                    final currentUser = ref.read(currentUserProvider).value;
                    if (currentUser == null || !currentUser.isProfileComplete) {
                      _showProfileRequiredDialog();
                    } else {
                      context.push(Routes.childForm);
                    }
                  },
                ),

                const SizedBox(height: AppSpacing.xl),

                const TipsHariIniCard(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Growmon',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Text(
                    'Tumbuh Kembang Si Kecil',
                    style: TextStyle(
                      color: Color(0xA6FFFFFF),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xl),
          child: Consumer(
            builder: (context, ref, _) {
              final unreadAsync = ref.watch(unreadCountProvider);
              final unreadCount = unreadAsync.valueOrNull ?? 0;
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed:
                        () => context.push(Routes.notifications).then((_) {
                          // Refresh badge setelah kembali dari halaman notifikasi
                          ref.invalidate(unreadCountProvider);
                        }),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFFE91E8C),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : unreadCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showProfileRequiredDialog() async {
    final currentUser = ref.read(currentUserProvider).value;
    final isProfileIncomplete =
        currentUser == null || !currentUser.isProfileComplete;

    if (!isProfileIncomplete) return;

    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  color: Color(0xFF880E4F),
                  size: 28,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Lengkapi Profil',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ),
              ],
            ),
            content: const Text(
              'Sebelum menambah data anak, silakan lengkapi profil orang tua terlebih dahulu.',
              style: TextStyle(fontSize: 15),
            ),
            actions: [
              
              FilledButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  context.go(Routes.completeProfile);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF880E4F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Lengkapi Profil Sekarang'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Nanti Saja'),
              ),
            ],
          ),
    );
  }

  Future<void> _confirmDeleteChild(ChildModel child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder:
          (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFF880E4F),
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'Hapus Data Anak?',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ],
            ),
            content: Text(
              'Data "${child.name}" akan dihapus secara permanen.',
              style: const TextStyle(fontSize: 15),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF880E4F),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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

    if (success) {
      setState(() => _popupShown = true);
      _showDeleteSuccessPopup(child.name);
      final selectedId = ref.read(selectedChildProvider);
      if (selectedId == child.id) {
        ref.read(selectedChildProvider.notifier).state = null;
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus "${child.name}". Coba lagi.'),
          backgroundColor: const Color(0xFFE53935),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.lg),
          ),
        ),
      );
    }
  }
}

class _HeroSection extends ConsumerWidget {
  final String name;

  const _HeroSection({required this.name});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(connectivityStatusProvider);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: -30,
            child: Blob(
              size: 180,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 40,
            right: 40,
            child: Blob(
              size: 90,
              color: AppColors.primaryLight.withValues(alpha: 0.1),
            ),
          ),
          Positioned(
            bottom: 10,
            left: -20,
            child: Blob(
              size: 130,
              color: Colors.white.withValues(alpha: 0.04),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 50, AppSpacing.xl, 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          isOnline
                                              ? const Color(0xFF69F0AE)
                                              : const Color(0xFFB0B0B0),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    isOnline
                                        ? 'AKTIF SEKARANG'
                                        : 'MODE OFFLINE',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Halo, $name!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pantau tumbuh kembang si kecil hari ini.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
