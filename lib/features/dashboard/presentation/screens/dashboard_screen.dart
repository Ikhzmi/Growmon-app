import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/constants/location_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../../shared/models/child_model.dart';
import '../../../auth/presentation/providers/notification_provider.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../core/network/connectivity_service.dart';
import '../widgets/tips_hari_ini_card.dart';
import '../widgets/notification_permission_sheet.dart';
import '../../../../core/notifications/notification_service.dart';

class _Palette {
  static const rose900 = Color(0xFF880E4F);

  static const rose600 = Color(0xFFE91E8C);
  static const rose100 = Color(0xFFFCE4EC);
  static const rose50 = Color(0xFFFFF0F5);

  static const violet500 = Color(0xFF9C27B0);
  static const violet100 = Color(0xFFF3E5F5);

  static const surface = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFFAF5F8);
  static const ink900 = Color(0xFF1A0A12);
  static const ink600 = Color(0xFF5C3A4A);
  static const ink300 = Color(0xFFB08090);

  static const emerald = Color(0xFF00897B);
  static const emeraldBg = Color(0xFFE0F2F1);
}

class _R {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const pill = 100.0;
}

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
    // Cek context masih valid (belum di-dispose) sebelum tampilkan sheet
    if (!context.mounted) return;

    ref.read(notificationPromptShownProvider.notifier).markShown();

    // Tampilkan sheet dan handle hasil
    final requested = await NotificationPermissionSheet.show(context);
    if (requested == true) {
      // User klik "Aktifkan" → request permission + invalidate banner
      await NotificationService.instance.requestPermission();
      ref.invalidate(notificationPermissionStatusProvider);
    }
  }

  void _checkForSuccessArgs(Object? extra) {
    if (_popupShown) return;
    if (extra != null && extra is Map<String, dynamic>) {
      final addedChildName = extra['addedChildName'] as String?;
      final profileCompleted = extra['profileCompleted'] as bool?;
      if (addedChildName != null) {
        _popupShown = true;
        _showChildAddedSuccessPopup(addedChildName);
      } else if (profileCompleted == true) {
        _popupShown = true;
        _showProfileCompletedSuccessPopup();
      }
    }
  }

  void _showChildAddedSuccessPopup(String childName) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder:
          (ctx) => _ChildAddedSuccessPopup(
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
      builder:
          (ctx) => _ChildAddedSuccessPopup(
            childName: '\u2728 Profil Lengkap!',
            title: 'Profil Lengkap!',
            subtitle:
                'Data profil orang tua berhasil disimpan. Pantau tumbuh kembang si kecil sekarang!',
            icon: Icons.person_pin_rounded,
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
          // Build immunization data map from child's immunization list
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
        backgroundColor: _Palette.canvas,
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(),
        body: RefreshIndicator(
          color: _Palette.rose600,
          edgeOffset: MediaQuery.of(context).padding.top + kToolbarHeight,
          notificationPredicate: (notification) => notification.depth == 1,
          onRefresh: () async {
            await ConnectivityService.instance.checkConnectionRealtime();
            ref.invalidate(currentUserProvider);
            ref.invalidate(childrenProvider);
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
            loading: () => const _BodySkeleton(),
            error:
                (e, _) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                final status = ref.read(notificationPermissionStatusProvider).valueOrNull;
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
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: currentUserAsync.when(
              data: (user) => _HeroSection(name: user?.fullName ?? 'Bunda'),
              loading: () => const _HeroSkeleton(),
              error: (e, s) => _HeroSection(name: 'Bunda'),
            ),
          ),

          SliverToBoxAdapter(
            child: currentUserAsync.when(
              data: (user) {
                if (user != null && !user.isProfileComplete) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _R.md),
                    child: _ProfileIncompleteBanner(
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

          SliverToBoxAdapter(
            child: _NotificationPermissionBanner(),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(_R.md, 0, _R.md, 120),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _ChildrenListSection(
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

                const SizedBox(height: _R.lg),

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
      backgroundColor: _Palette.rose900,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleSpacing: 0,
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _R.lg),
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
          padding: const EdgeInsets.only(right: _R.lg),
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

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '"${child.name}" berhasil dihapus'
              : 'Gagal menghapus. Coba lagi.',
        ),
        backgroundColor: success ? _Palette.emerald : const Color(0xFFE53935),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_R.md),
        ),
      ),
    );

    if (success) {
      final selectedId = ref.read(selectedChildProvider);
      if (selectedId == child.id) {
        ref.read(selectedChildProvider.notifier).state = null;
      }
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
        color: _Palette.rose900,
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
            child: _Blob(
              size: 180,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 40,
            right: 40,
            child: _Blob(
              size: 90,
              color: _Palette.rose600.withValues(alpha: 0.35),
            ),
          ),
          Positioned(
            bottom: 10,
            left: -20,
            child: _Blob(
              size: 130,
              color: Colors.white.withValues(alpha: 0.04),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_R.lg, 50, _R.lg, 60),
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
                                borderRadius: BorderRadius.circular(_R.pill),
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

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  const _Blob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );
}

class _ChildrenListSection extends StatelessWidget {
  final List<ChildModel> children;
  final ValueChanged<String> onChildTap;
  final ValueChanged<String> onEdit;
  final ValueChanged<ChildModel> onDelete;
  final VoidCallback onAddChild;

  const _ChildrenListSection({
    required this.children,
    required this.onChildTap,
    required this.onEdit,
    required this.onDelete,
    required this.onAddChild,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(label: 'ANAKKU', accentColor: _Palette.rose600),
          const SizedBox(height: 14),
          ...children.map(
            (child) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ChildVerticalCard(
                child: child,
                onTap: () => onChildTap(child.id),
                onEdit: () => onEdit(child.id),
                onDelete: () => onDelete(child),
              ),
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onAddChild,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _Palette.rose100.withValues(alpha: 0.5),
                  style: BorderStyle.solid,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: _Palette.rose600,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tambah Anak',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _Palette.rose600,
                    ),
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

class _ChildVerticalCard extends StatelessWidget {
  final ChildModel child;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ChildVerticalCard({
    required this.child,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _Palette.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: _Palette.rose600.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _Palette.rose50,
                  shape: BoxShape.circle,
                  border: Border.all(color: _Palette.rose100, width: 1.5),
                ),
                child: ClipOval(
                  child:
                      child.photoUrl != null && child.photoUrl!.isNotEmpty
                          ? Image.network(
                            child.photoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => AvatarUtils.childAvatar(
                                  ageMonths: child.ageMonths,
                                ),
                          )
                          : AvatarUtils.childAvatar(ageMonths: child.ageMonths),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _Palette.ink900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Usia ${child.ageMonths} bulan',
                      style: TextStyle(fontSize: 14, color: _Palette.ink300),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: _Palette.ink300,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}



class _AgeBasedGuideSection extends ConsumerWidget {
  final String childId;
  const _AgeBasedGuideSection({required this.childId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider(childId));
    return summaryAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (e, _) => const SizedBox.shrink(),
      data: (summary) {
        if (summary == null) return const SizedBox.shrink();
        final child = summary['child'] as ChildModel;
        final ageMonths = child.ageMonths;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NutritionMenuSection(ageMonths: ageMonths),
            const SizedBox(height: 24),
            _AgeFilteredMpasiSection(ageMonths: ageMonths),
          ],
        );
      },
    );
  }
}

class _AgeFilteredMpasiSection extends StatelessWidget {
  final int ageMonths;
  const _AgeFilteredMpasiSection({required this.ageMonths});

  static const _allGuides = {
    '0–5 Bulan': <_MpasiCard>[],
    '6–8 Bulan': [
      _MpasiCard(
        stage: '6–8 Bulan',
        title: 'Bubur Labu Kuning Ayam',
        duration: '20 menit',
        difficulty: 'Mudah',
        steps: [
          '100g labu kuning, kukus hingga lunak (~10 mnt)',
          '50g dada ayam, rebus & suwir halus',
          'Blender labu + ayam + 2 sdm ASI/sufor',
          'Saring hingga tekstur sangat halus',
          'Sajikan hangat, porsi 2–3 sdm makan',
        ],
        nutrition: '~85 kkal · Protein 6g · Vit A tinggi',
        color: Color(0xFFF57C00),
        bg: Color(0xFFFFF8E1),
        icon: Icons.soup_kitchen_rounded,
      ),
      _MpasiCard(
        stage: '6–8 Bulan',
        title: 'Puree Pisang Alpukat',
        duration: '10 menit',
        difficulty: 'Mudah',
        steps: [
          '½ buah pisang matang, haluskan',
          '¼ buah alpukat matang, keruk dagingnya',
          'Campur & blender halus',
          'Tambahkan 1 sdm ASI jika terlalu kental',
          'Sajikan segera, porsi 2–4 sdm',
        ],
        nutrition: '~110 kkal · Lemak baik · Kalium tinggi',
        color: Color(0xFF2E7D32),
        bg: Color(0xFFE8F5E9),
        icon: Icons.eco_rounded,
      ),
      _MpasiCard(
        stage: '6–8 Bulan',
        title: 'Bubur Beras Merah Tempe',
        duration: '25 menit',
        difficulty: 'Mudah',
        steps: [
          '3 sdm beras merah, masak menjadi bubur',
          '30g tempe, kukus & haluskan',
          'Campurkan tempe halus ke bubur panas',
          'Tambahkan 1 sdt minyak kelapa murni',
          'Saring atau blender, sajikan hangat',
        ],
        nutrition: '~95 kkal · Protein nabati · Serat tinggi',
        color: Color(0xFF795548),
        bg: Color(0xFFEFEBE9),
        icon: Icons.grain_rounded,
      ),
    ],
    '9–11 Bulan': [
      _MpasiCard(
        stage: '9–11 Bulan',
        title: 'Tim Ikan Kakap Bayam',
        duration: '25 menit',
        difficulty: 'Mudah',
        steps: [
          '80g ikan kakap fillet, pastikan bebas duri',
          '3 lembar daun bayam, cuci bersih',
          '3 sdm nasi putih',
          'Kukus ikan + bayam 8 menit hingga matang',
          'Tumbuk kasar, campur nasi, sajikan hangat',
        ],
        nutrition: '~120 kkal · Protein 10g · Zat Besi tinggi',
        color: Color(0xFF00897B),
        bg: Color(0xFFE0F2F1),
        icon: Icons.set_meal_rounded,
      ),
      _MpasiCard(
        stage: '9–11 Bulan',
        title: 'Finger Food Kukis Oat Pisang',
        duration: '20 menit',
        difficulty: 'Mudah',
        steps: [
          '50g oatmeal, haluskan',
          '1 buah pisang matang, lumatkan',
          'Campur oatmeal + pisang hingga adonan rata',
          'Bentuk kecil-kecil, panggang 180°C 15 mnt',
          'Dinginkan sebelum diberikan ke bayi',
        ],
        nutrition: '~85 kkal · Karbohidrat kompleks · Kalium',
        color: Color(0xFFF57C00),
        bg: Color(0xFFFFF8E1),
        icon: Icons.cookie_outlined,
      ),
      _MpasiCard(
        stage: '9–11 Bulan',
        title: 'Nasi Tim Tahu Wortel',
        duration: '20 menit',
        difficulty: 'Mudah',
        steps: [
          '50g tahu putih, potong kecil-kecil',
          '1 buah wortel sedang, parut kasar',
          '4 sdm nasi setengah matang',
          'Tim semua bahan + 150ml kaldu ayam',
          'Tim hingga matang & bertekstur lembut',
        ],
        nutrition: '~105 kkal · Protein nabati · Beta-karoten',
        color: Color(0xFFE91E8C),
        bg: Color(0xFFFCE4EC),
        icon: Icons.restaurant_rounded,
      ),
    ],
    '12–23 Bulan': [
      _MpasiCard(
        stage: '12–23 Bulan',
        title: 'Nasi Tim Hati Ayam Wortel',
        duration: '30 menit',
        difficulty: 'Sedang',
        steps: [
          '50g hati ayam, rebus & haluskan',
          '1 buah wortel sedang, parut halus',
          '4 sdm nasi setengah matang',
          'Tumis bawang putih, masukkan hati + wortel',
          'Tambahkan nasi + 200ml kaldu, tim 10 mnt',
        ],
        nutrition: '~150 kkal · Zat Besi 7mg · Vit A sangat tinggi',
        color: Color(0xFFE91E8C),
        bg: Color(0xFFFCE4EC),
        icon: Icons.ramen_dining_rounded,
      ),
      _MpasiCard(
        stage: '12–23 Bulan',
        title: 'Sup Ayam Sayuran Lembut',
        duration: '35 menit',
        difficulty: 'Sedang',
        steps: [
          '80g dada ayam, potong kecil-kecil',
          '1 buah wortel, potong dadu kecil',
          '2 kuntum brokoli, potong kecil',
          '3 sdm kentang potong kecil',
          'Rebus semua bahan + kaldu hingga lunak',
        ],
        nutrition: '~140 kkal · Protein 12g · Multi-vitamin',
        color: Color(0xFF1565C0),
        bg: Color(0xFFE3F2FD),
        icon: Icons.soup_kitchen_rounded,
      ),
      _MpasiCard(
        stage: '12–23 Bulan',
        title: 'Telur Dadar Sayuran',
        duration: '15 menit',
        difficulty: 'Mudah',
        steps: [
          '2 butir telur, kocok rata',
          '2 sdm bayam cincang halus',
          '2 sdm wortel parut halus',
          'Campur sayuran dengan kocokan telur',
          'Goreng tipis dengan sedikit minyak kelapa',
        ],
        nutrition: '~130 kkal · Protein lengkap · Zat Besi',
        color: Color(0xFF558B2F),
        bg: Color(0xFFF1F8E9),
        icon: Icons.egg_alt_rounded,
      ),
    ],
    '≥ 24 Bulan': [
      _MpasiCard(
        stage: '≥ 24 Bulan',
        title: 'Nasi + Ayam Kecap + Sayur',
        duration: '30 menit',
        difficulty: 'Sedang',
        steps: [
          '100g ayam, potong & marinasi kecap + bawang',
          'Goreng ayam hingga matang & kekuningan',
          'Tumis sayur (wortel, buncis, jagung)',
          '1 porsi nasi putih hangat',
          'Sajikan lengkap dengan sup/soto bening',
        ],
        nutrition: '~280 kkal · Protein 22g · Multi-mineral',
        color: Color(0xFF558B2F),
        bg: Color(0xFFF1F8E9),
        icon: Icons.dinner_dining_rounded,
      ),
      _MpasiCard(
        stage: '≥ 24 Bulan',
        title: 'Oatmeal Susu Buah Segar',
        duration: '10 menit',
        difficulty: 'Mudah',
        steps: [
          '5 sdm oatmeal instant',
          '200ml susu UHT full cream',
          'Masak hingga kental & creamy',
          'Tambahkan potongan stroberi/mangga/pisang',
          'Beri 1 sdt madu untuk anak >1 tahun',
        ],
        nutrition: '~250 kkal · Serat tinggi · Kalsium · Vit C',
        color: Color(0xFFE91E8C),
        bg: Color(0xFFFCE4EC),
        icon: Icons.breakfast_dining_rounded,
      ),
      _MpasiCard(
        stage: '≥ 24 Bulan',
        title: 'Soto Ayam Bening',
        duration: '45 menit',
        difficulty: 'Sedang',
        steps: [
          '150g ayam, rebus dengan bumbu',
          'Saring kaldu, suwir ayam halus',
          'Rebus bihun, tauge, & kol sebentar',
          'Tata bihun + ayam dalam mangkuk',
          'Siram kaldu panas, taburi bawang goreng',
        ],
        nutrition: '~220 kkal · Protein 18g · Elektrolit alami',
        color: Color(0xFF1565C0),
        bg: Color(0xFFE3F2FD),
        icon: Icons.ramen_dining_rounded,
      ),
    ],
  };

  static String _getAgeKey(int months) {
    if (months < 6) return '0–5 Bulan';
    if (months < 9) return '6–8 Bulan';
    if (months < 12) return '9–11 Bulan';
    if (months < 24) return '12–23 Bulan';
    return '≥ 24 Bulan';
  }

  static Color _getAgeColor(int months) {
    if (months < 6) return const Color(0xFF00897B);
    if (months < 9) return const Color(0xFFF57C00);
    if (months < 12) return const Color(0xFF00897B);
    if (months < 24) return const Color(0xFFE91E8C);
    return const Color(0xFF558B2F);
  }

  @override
  Widget build(BuildContext context) {
    final key = _getAgeKey(ageMonths);
    final guides = _allGuides[key] ?? [];
    final color = _getAgeColor(ageMonths);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(label: 'PANDUAN RESEP MPASI', accentColor: color),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.child_care_rounded, size: 12, color: color),
              const SizedBox(width: 5),
              Text(
                'Usia $key · ${guides.isEmpty ? "ASI Eksklusif" : "${guides.length} resep"}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (guides.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.water_drop_rounded,
                  size: 48,
                  color: color.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 12),
                Text(
                  'ASI Eksklusif',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif tanpa\nmakanan tambahan apapun.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: const Color(0xFF888888),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          )
        else
          SizedBox(
            height: 300,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: guides.length,
              separatorBuilder: (_, i) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) => _MpasiCardWidget(card: guides[i]),
            ),
          ),
      ],
    );
  }
}

class _NutritionMenuSection extends StatefulWidget {
  final int ageMonths;
  const _NutritionMenuSection({required this.ageMonths});
  @override
  State<_NutritionMenuSection> createState() => _NutritionMenuSectionState();
}

class _NutritionMenuSectionState extends State<_NutritionMenuSection> {
  int _activeDay = 0;

  static _AgeGroup _getGroup(int months) {
    if (months < 6) {
      return _AgeGroup(
        label: '0–5 Bulan',
        note: 'ASI eksklusif — tidak diperlukan makanan tambahan.',
        menus: [],
        color: const Color(0xFF00897B),
        bg: const Color(0xFFE0F2F1),
        icon: Icons.water_drop_rounded,
      );
    } else if (months < 9) {
      return _AgeGroup(
        label: '6–8 Bulan',
        note: 'MPASI awal: tekstur halus/puree, 2–3× sehari.',
        color: const Color(0xFFE91E8C),
        bg: const Color(0xFFFCE4EC),
        icon: Icons.blender_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal(
              'Pagi',
              'Bubur susu + puree labu kuning',
              Icons.wb_sunny_outlined,
            ),
            _Meal(
              'Siang',
              'Puree ayam + wortel halus',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Sore', 'Puree pisang + ASI', Icons.nightlight_outlined),
          ]),
          _DayMenu('Selasa', [
            _Meal(
              'Pagi',
              'Bubur beras + puree brokoli',
              Icons.wb_sunny_outlined,
            ),
            _Meal(
              'Siang',
              'Puree ikan kakap + bayam',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Sore', 'Puree pepaya + ASI', Icons.nightlight_outlined),
          ]),
          _DayMenu('Rabu', [
            _Meal(
              'Pagi',
              'Bubur susu + puree ubi ungu',
              Icons.wb_sunny_outlined,
            ),
            _Meal(
              'Siang',
              'Puree hati ayam + wortel',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Sore', 'Puree alpukat + ASI', Icons.nightlight_outlined),
          ]),
        ],
      );
    } else if (months < 12) {
      return _AgeGroup(
        label: '9–11 Bulan',
        note: 'Tekstur cincang halus, 3× makan + 1–2× snack.',
        color: const Color(0xFFF57C00),
        bg: const Color(0xFFFFF8E1),
        icon: Icons.restaurant_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal(
              'Pagi',
              'Nasi tim ayam + wortel cincang',
              Icons.wb_sunny_outlined,
            ),
            _Meal(
              'Snack',
              'Finger food: kukis oat + pisang',
              Icons.fastfood_outlined,
            ),
            _Meal(
              'Siang',
              'Tim ikan + brokoli + nasi lembek',
              Icons.lunch_dining_outlined,
            ),
            _Meal(
              'Sore',
              'Bubur + telur dadar cincang',
              Icons.nightlight_outlined,
            ),
          ]),
          _DayMenu('Selasa', [
            _Meal(
              'Pagi',
              'Tim tahu + bayam + nasi lembek',
              Icons.wb_sunny_outlined,
            ),
            _Meal(
              'Snack',
              'Potongan pepaya + biscuit bayi',
              Icons.fastfood_outlined,
            ),
            _Meal(
              'Siang',
              'Tim daging sapi + kentang',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Sore', 'Bubur kacang hijau', Icons.nightlight_outlined),
          ]),
          _DayMenu('Rabu', [
            _Meal(
              'Pagi',
              'Nasi tim tempe + labu siam',
              Icons.wb_sunny_outlined,
            ),
            _Meal(
              'Snack',
              'Puding susu + potongan mangga',
              Icons.fastfood_outlined,
            ),
            _Meal(
              'Siang',
              'Tim ayam + jagung manis + nasi',
              Icons.lunch_dining_outlined,
            ),
            _Meal(
              'Sore',
              'Telur orak-arik + ubi kukus',
              Icons.nightlight_outlined,
            ),
          ]),
        ],
      );
    } else if (months < 24) {
      return _AgeGroup(
        label: '12–23 Bulan',
        note: 'Makanan keluarga tekstur lunak, 3× makan + 2× snack.',
        color: const Color(0xFF1565C0),
        bg: const Color(0xFFE3F2FD),
        icon: Icons.child_care_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal(
              'Pagi',
              'Nasi + telur ceplok + sup sayur',
              Icons.wb_sunny_outlined,
            ),
            _Meal('Snack', 'Buah potong + yogurt', Icons.fastfood_outlined),
            _Meal(
              'Siang',
              'Nasi + ayam goreng + tumis bayam',
              Icons.lunch_dining_outlined,
            ),
            _Meal(
              'Snack',
              'Roti gandum + selai kacang',
              Icons.fastfood_outlined,
            ),
            _Meal(
              'Malam',
              'Nasi + ikan kukus + buncis',
              Icons.nightlight_outlined,
            ),
          ]),
          _DayMenu('Selasa', [
            _Meal(
              'Pagi',
              'Bubur ayam + kerupuk + acar',
              Icons.wb_sunny_outlined,
            ),
            _Meal('Snack', 'Pisang + susu UHT', Icons.fastfood_outlined),
            _Meal(
              'Siang',
              'Nasi + tempe bacem + capcay',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Snack', 'Ubi rebus + jus jeruk', Icons.fastfood_outlined),
            _Meal(
              'Malam',
              'Nasi + daging sapi + sayur asem',
              Icons.nightlight_outlined,
            ),
          ]),
          _DayMenu('Rabu', [
            _Meal(
              'Pagi',
              'Roti panggang + telur + susu',
              Icons.wb_sunny_outlined,
            ),
            _Meal('Snack', 'Kacang rebus + air putih', Icons.fastfood_outlined),
            _Meal(
              'Siang',
              'Nasi + tahu goreng + tumis kangkung',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Snack', 'Apel potong + keju', Icons.fastfood_outlined),
            _Meal(
              'Malam',
              'Nasi + sop ayam + perkedel',
              Icons.nightlight_outlined,
            ),
          ]),
        ],
      );
    } else {
      return _AgeGroup(
        label: '≥ 24 Bulan',
        note: 'Makanan keluarga lengkap, 3× makan + 2× snack sehat.',
        color: const Color(0xFF558B2F),
        bg: const Color(0xFFF1F8E9),
        icon: Icons.dinner_dining_rounded,
        menus: [
          _DayMenu('Senin', [
            _Meal(
              'Pagi',
              'Nasi goreng telur + jus jeruk',
              Icons.wb_sunny_outlined,
            ),
            _Meal('Snack', 'Roti gandum + susu', Icons.fastfood_outlined),
            _Meal(
              'Siang',
              'Nasi + ikan bakar + lalapan',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Snack', 'Buah campuran', Icons.fastfood_outlined),
            _Meal(
              'Malam',
              'Nasi + soto ayam + perkedel',
              Icons.nightlight_outlined,
            ),
          ]),
          _DayMenu('Selasa', [
            _Meal('Pagi', 'Oatmeal susu + buah beri', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Pisang + yogurt', Icons.fastfood_outlined),
            _Meal(
              'Siang',
              'Nasi + rendang + sayur bayam',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Snack', 'Ubi kukus + teh tawar', Icons.fastfood_outlined),
            _Meal(
              'Malam',
              'Nasi + pepes tahu + bening bayam',
              Icons.nightlight_outlined,
            ),
          ]),
          _DayMenu('Rabu', [
            _Meal('Pagi', 'Mie rebus telur + sayuran', Icons.wb_sunny_outlined),
            _Meal('Snack', 'Alpukat + susu UHT', Icons.fastfood_outlined),
            _Meal(
              'Siang',
              'Nasi + ayam kecap + capcay',
              Icons.lunch_dining_outlined,
            ),
            _Meal('Snack', 'Kacang edamame kukus', Icons.fastfood_outlined),
            _Meal(
              'Malam',
              'Nasi + sup iga + tahu bacem',
              Icons.nightlight_outlined,
            ),
          ]),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = _getGroup(widget.ageMonths);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(label: 'MENU GIZI SEIMBANG', accentColor: group.color),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: group.bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: group.color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: group.color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(group.icon, color: group.color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Usia ${group.label}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: group.color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      group.note,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: group.color.withValues(alpha: 0.75),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (group.menus.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.water_drop_rounded,
                  size: 40,
                  color: group.color.withValues(alpha: 0.4),
                ),
                const SizedBox(height: 10),
                Text(
                  'ASI Eksklusif',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: group.color,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF888888)),
                ),
              ],
            ),
          )
        else ...[
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: group.menus.length,
              itemBuilder: (ctx, i) {
                final sel = i == _activeDay;
                return GestureDetector(
                  onTap: () => setState(() => _activeDay = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: sel ? group.color : Colors.white,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: sel ? group.color : const Color(0xFFE0E0E0),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        group.menus[i].day,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : const Color(0xFF888888),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFF0E0E8)),
              boxShadow: [
                BoxShadow(
                  color: group.color.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children:
                  group.menus[_activeDay].meals.asMap().entries.map((e) {
                    final isLast =
                        e.key == group.menus[_activeDay].meals.length - 1;
                    final meal = e.value;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: group.bg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  meal.icon,
                                  color: group.color,
                                  size: 17,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      meal.time,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: group.color,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      meal.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1A0A12),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isLast)
                          const Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: Color(0xFFF5E5EC),
                          ),
                      ],
                    );
                  }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _AgeGroup {
  final String label, note;
  final Color color, bg;
  final IconData icon;
  final List<_DayMenu> menus;
  const _AgeGroup({
    required this.label,
    required this.note,
    required this.color,
    required this.bg,
    required this.icon,
    required this.menus,
  });
}

class _DayMenu {
  final String day;
  final List<_Meal> meals;
  const _DayMenu(this.day, this.meals);
}

class _Meal {
  final String time, name;
  final IconData icon;
  const _Meal(this.time, this.name, this.icon);
}

class _MpasiCard {
  final String stage, title, duration, difficulty, nutrition;
  final List<String> steps;
  final Color color, bg;
  final IconData icon;
  const _MpasiCard({
    required this.stage,
    required this.title,
    required this.duration,
    required this.difficulty,
    required this.steps,
    required this.nutrition,
    required this.color,
    required this.bg,
    required this.icon,
  });
}

class _MpasiCardWidget extends StatefulWidget {
  final _MpasiCard card;
  const _MpasiCardWidget({required this.card});
  @override
  State<_MpasiCardWidget> createState() => _MpasiCardWidgetState();
}

class _MpasiCardWidgetState extends State<_MpasiCardWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.card;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        width: 230,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: c.color.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: c.bg,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(c.icon, color: c.color, size: 20),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: c.bg,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              c.stage,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: c.color,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            c.title,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A0A12),
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      size: 12,
                      color: const Color(0xFF888888),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      c.duration,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF888888),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.bar_chart_rounded,
                      size: 12,
                      color: const Color(0xFF888888),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      c.difficulty,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF888888),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF0E0E8)),
                const SizedBox(height: 10),
                ...c.steps
                    .take(_expanded ? c.steps.length : 2)
                    .toList()
                    .asMap()
                    .entries
                    .map(
                      (e) => Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              margin: const EdgeInsets.only(right: 6, top: 1),
                              decoration: BoxDecoration(
                                color: c.bg,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${e.key + 1}',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: c.color,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                e.value,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF4A2030),
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Text(
                          _expanded ? 'Sembunyikan' : 'Lihat semua langkah',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: c.color,
                          ),
                        ),
                        Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 14,
                          color: c.color,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: c.bg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    c.nutrition,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: c.color,
                    ),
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

class _PuskesmasSection extends StatefulWidget {
  const _PuskesmasSection();
  @override
  State<_PuskesmasSection> createState() => _PuskesmasSectionState();
}

class _PuskesmasSectionState extends State<_PuskesmasSection> {
  bool _showPosyandu = false;

  List<HealthcareFacility> get _facilityList =>
      _showPosyandu
          ? LocationConstants.posyanduList
          : LocationConstants.puskesmasList;

  @override
  Widget build(BuildContext context) {
    final list = _facilityList;
    final activeColor =
        _showPosyandu ? AppColors.posyanduColor : AppColors.puskesmaColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          label: 'LAYANAN KESEHATAN TERDEKAT',
          accentColor: activeColor,
        ),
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
                child: _ToggleTab(
                  label: 'Puskesmas',
                  active: !_showPosyandu,
                  activeColor: AppColors.puskesmaColor,
                  onTap: () => setState(() => _showPosyandu = false),
                ),
              ),
              Expanded(
                child: _ToggleTab(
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
            border: Border.all(
              color: const Color(0xFFFFCC02).withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 15,
                color: Color(0xFFF57C00),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _showPosyandu
                      ? 'Jadwal posyandu dapat berubah. Hubungi kader desa untuk konfirmasi.'
                      : 'Jam layanan dapat berubah di hari libur nasional.',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFFE65100),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...list.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FacilityCard(data: f),
          ),
        ),
        GestureDetector(
          onTap: () {
            // TODO: launchUrl(Uri.parse('https://maps.google.com/?q=puskesmas+perbaungan'));
          },
          child: Container(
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
                Text(
                  'Buka di Google Maps',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: activeColor,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.open_in_new_rounded, size: 13, color: activeColor),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FacilityCard extends StatelessWidget {
  final HealthcareFacility data;
  const _FacilityCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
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
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: data.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 12, color: const Color(0xFF9E7D89)),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF6B3F52),
            height: 1.35,
          ),
        ),
      ),
    ],
  );
}

class _ToggleTab extends StatelessWidget {
  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;
  const _ToggleTab({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: active ? activeColor : Colors.transparent,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : const Color(0xFF888888),
          ),
        ),
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final Color accentColor;
  const _SectionHeader({required this.label, required this.accentColor});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 3,
        height: 16,
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: _Palette.ink600,
          letterSpacing: 1.1,
        ),
      ),
    ],
  );
}

class _ProfileIncompleteBanner extends StatelessWidget {
  final VoidCallback onComplete;

  const _ProfileIncompleteBanner({required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(_R.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF667EEA), const Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(_R.lg),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            left: -10,
            bottom: -15,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(_R.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.person_outline_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: _R.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Lengkapi Profil Anda',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tambahkan informasi diri untuk pengalaman terbaik.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.85),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: onComplete,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Isi Sekarang',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF667EEA),
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Color(0xFF667EEA),
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChildAddedSuccessPopup extends StatefulWidget {
  final String childName;
  final VoidCallback onDismiss;
  final String? subtitle;
  final IconData? icon;
  final String? title;

  const _ChildAddedSuccessPopup({
    required this.childName,
    required this.onDismiss,
    this.subtitle,
    this.icon,
    this.title,
  });

  @override
  State<_ChildAddedSuccessPopup> createState() =>
      _ChildAddedSuccessPopupState();
}

class _ChildAddedSuccessPopupState extends State<_ChildAddedSuccessPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;
  late Animation<double> _checkAnim;
  late Animation<double> _rotateAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _scaleAnim = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut),
      ),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    _checkAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.9, curve: Curves.fastOutSlowIn),
      ),
    );

    _rotateAnim = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.rotate(
            angle: _rotateAnim.value,
            child: ScaleTransition(scale: _scaleAnim, child: child),
          );
        },
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _Palette.rose100, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: _Palette.rose600.withOpacity(0.18),
                  blurRadius: 36,
                  offset: const Offset(0, 16),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.9),
                  blurRadius: 0,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -8,
                  left: 40,
                  child: AnimatedBuilder(
                    animation: _checkAnim,
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _checkAnim.value,
                        child: const Icon(
                          Icons.auto_awesome,
                          color: Color(0xFFFFB1C2),
                          size: 16,
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 24,
                  right: 36,
                  child: AnimatedBuilder(
                    animation: _checkAnim,
                    builder: (context, _) {
                      return Transform.scale(
                        scale: _checkAnim.value,
                        child: const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFD54F),
                          size: 14,
                        ),
                      );
                    },
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _checkAnim,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF8DA1), Color(0xFFAD2B57)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFAD2B57).withOpacity(0.35),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              widget.icon ?? Icons.child_care_rounded,
                              size: 46,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      widget.title ?? 'Anak Ditambahkan!',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _Palette.rose900,
                        letterSpacing: -0.3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    if (widget.subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          widget.subtitle!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 13,
                            color: _Palette.ink600,
                            height: 1.5,
                          ),
                        ),
                      )
                    else
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 14,
                            color: _Palette.ink600,
                            height: 1.5,
                          ),
                          children: [
                            TextSpan(
                              text: widget.childName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _Palette.rose900,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ' berhasil ditambahkan.\nMulai pantau tumbuh kembangnya!',
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _checkAnim,
                      builder: (context, child) {
                        return Container(
                          height: 5,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _Palette.rose50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _checkAnim.value,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF8DA1),
                                    Color(0xFFAD2B57),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFAD2B57,
                                    ).withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: widget.onDismiss,
                      style: TextButton.styleFrom(
                        foregroundColor: _Palette.rose900,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 8,
                        ),
                      ),
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationPermissionBanner extends ConsumerWidget {
  const _NotificationPermissionBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(notificationPermissionStatusProvider);
    final status = statusAsync.valueOrNull;

    if (status == null ||
        status == NotificationPermissionStatus.granted) {
      return const SizedBox.shrink();
    }

    final isPermanentlyDenied =
        status == NotificationPermissionStatus.permanentlyDenied;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: _R.md, vertical: 8),
      padding: const EdgeInsets.all(_R.md),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(_R.md),
        border: Border.all(
          color: const Color(0xFFFFCC02).withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isPermanentlyDenied
                  ? Icons.notifications_off_rounded
                  : Icons.notifications_active_rounded,
              color: const Color(0xFFE91E8C),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPermanentlyDenied
                      ? 'Notifikasi Nonaktif'
                      : 'Aktifkan Notifikasi',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A0A12),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isPermanentlyDenied
                      ? 'Izinkan notifikasi di pengaturan aplikasi.'
                      : 'Terima pengingat tumbuh kembang & imunisasi.',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11.5,
                    color: Color(0xFF5C3A4A),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isPermanentlyDenied)
            IconButton(
              icon: const Icon(
                Icons.settings_rounded,
                color: Color(0xFF880E4F),
                size: 22,
              ),
              tooltip: 'Buka Pengaturan',
              onPressed: () async {
                await NotificationService.instance.openAppSettings();
              },
            )
          else
            FilledButton(
              onPressed: () async {
                await NotificationService.instance.requestPermission();
                ref.invalidate(notificationPermissionStatusProvider);
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF880E4F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                minimumSize: const Size(0, 36),
              ),
              child: const Text(
                'Aktifkan',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _Palette.rose900,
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
            child: _Blob(
              size: 180,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 40,
            right: 40,
            child: _Blob(
              size: 90,
              color: _Palette.rose600.withValues(alpha: 0.35),
            ),
          ),
          Positioned(
            bottom: 10,
            left: -20,
            child: _Blob(
              size: 130,
              color: Colors.white.withValues(alpha: 0.04),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_R.lg, 50, _R.lg, 60),
              child: Shimmer.fromColors(
                baseColor: Colors.white.withValues(alpha: 0.15),
                highlightColor: Colors.white.withValues(alpha: 0.35),
                child: Row(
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
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(_R.pill),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Container(
                                  width: 60,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: 180,
                            height: 28,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 220,
                            height: 14,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(6),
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
        ],
      ),
    );
  }
}

class _BodySkeleton extends StatelessWidget {
  const _BodySkeleton();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HeroSkeleton(),
          Padding(
            padding: const EdgeInsets.fromLTRB(_R.md, 24, _R.md, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: const Color(0xFFE8D0DC),
                  highlightColor: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 3,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 60,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Child Card Skeleton 1
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 140,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 80,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Child Card Skeleton 2
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 120,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: 60,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Add Child Card Skeleton
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_circle_outline,
                              color: Colors.white,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 80,
                              height: 14,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Tips Section Header
                      Row(
                        children: [
                          Container(
                            width: 3,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 70,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],
                  ),
                ),

                // Tips Card Skeleton (matching actual dark card layout)
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A0A12),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF880E4F).withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Shimmer.fromColors(
                    baseColor: Colors.white.withValues(alpha: 0.12),
                    highlightColor: Colors.white.withValues(alpha: 0.28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 14,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(100),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 40,
                              height: 10,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: 180,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 240,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 200,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
