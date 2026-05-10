// dashboard_screen.dart — Premium Redesign
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

// ─── Design Tokens ──────────────────────────────────────────────────────────
class _Palette {
  // Rose-Blush brand palette
  static const rose900 = Color(0xFF880E4F);
  static const rose800 = Color(0xFFAD1457);
  static const rose600 = Color(0xFFE91E8C);
  static const rose500 = Color(0xFFF06292);
  static const rose200 = Color(0xFFF48FB1);
  static const rose100 = Color(0xFFFCE4EC);
  static const rose50 = Color(0xFFFFF0F5);

  // Lavender accent
  static const violet500 = Color(0xFF9C27B0);
  static const violet100 = Color(0xFFF3E5F5);

  // Surface & Text
  static const surface = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFFAF5F8);
  static const ink900 = Color(0xFF1A0A12);
  static const ink600 = Color(0xFF5C3A4A);
  static const ink300 = Color(0xFFB08090);

  // Status
  static const emerald = Color(0xFF00897B);
  static const emeraldBg = Color(0xFFE0F2F1);
  static const amber = Color(0xFFFF8F00);
  static const amberBg = Color(0xFFFFF8E1);
}

class _R {
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const pill = 100.0;
}

// ─── Screen ─────────────────────────────────────────────────────────────────
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(currentUserProvider);
    final childrenAsync = ref.watch(childrenProvider);
    final selectedChildId = ref.watch(selectedChildProvider);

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
      error: (_, __) {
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
        appBar: _buildAppBar(currentUserAsync),
        body: childrenAsync.when(
          loading: () => const _BodySkeleton(),
          error: (e, _) => Center(child: Text('Error: $e')),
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

            final activeId =
                selectedChildId ?? (hasChild ? children.first.id : null);

            return FadeTransition(
              opacity: _fadeAnim,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // ── Hero ───────────────────────────────────────
                  SliverToBoxAdapter(
                    child: currentUserAsync.when(
                      data:
                          (user) => _HeroSection(
                            name: user?.fullName ?? 'Bunda',
                            children: children,
                            activeChildId: activeId,
                            onChildTap:
                                (id) =>
                                    ref
                                        .read(selectedChildProvider.notifier)
                                        .state = id,
                            onAddChild: () => context.push(Routes.childForm),
                          ),
                      loading: () => const _HeroSkeleton(),
                      error:
                          (_, __) => _HeroSection(
                            name: 'Bunda',
                            children: children,
                            activeChildId: activeId,
                            onChildTap:
                                (id) =>
                                    ref
                                        .read(selectedChildProvider.notifier)
                                        .state = id,
                            onAddChild: () => context.push(Routes.childForm),
                          ),
                    ),
                  ),

                  // ── Body ───────────────────────────────────────
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(_R.md, 0, _R.md, 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        if (activeId != null) ...[
                          _ChildContentSection(
                            childId: activeId,
                            onEdit:
                                (id) =>
                                    context.push(Routes.editChildWithId(id)),
                            onDelete: _confirmDeleteChild,
                          ),
                        ] else ...[
                          const SizedBox(height: 48),
                          const _EmptyChildState(),
                        ],
                        const SizedBox(height: _R.xxl),
                        _MenuSection(
                          selectedChildId: activeId,
                          onRequireChild: _showRequireChildSnack,
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: const AppBottomNav(
          activeTab: BottomNavTab.beranda,
        ),
      ),
    );
  }

  // ── AppBar ──────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(AsyncValue<dynamic> userAsync) {
    final name = userAsync.asData?.value?.fullName ?? '';
    final initials =
        name.isNotEmpty
            ? name
                .trim()
                .split(' ')
                .take(2)
                .map((w) => w[0])
                .join()
                .toUpperCase()
            : 'G';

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
            // Avatar circle
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.15),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Wordmark
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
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
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const Spacer(),
            // Notification bell
            GestureDetector(
              onTap: () {},
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRequireChildSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Silakan pilih atau tambah anak terlebih dahulu'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _Palette.rose800,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_R.md),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteChild(ChildModel child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder:
          (ctx) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(_R.xl),
            ),
            child: Padding(
              padding: const EdgeInsets.all(_R.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(_R.md),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFE53935),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: _R.md),
                  Text(
                    'Hapus Data Anak?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _Palette.ink900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Data "${child.name}" akan dihapus secara permanen.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: _Palette.ink600,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: _R.xl),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            side: const BorderSide(color: Color(0xFFE0D0D8)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_R.pill),
                            ),
                          ),
                          child: Text(
                            'Batal',
                            style: TextStyle(
                              color: _Palette.ink600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE53935),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(_R.pill),
                            ),
                          ),
                          child: const Text(
                            'Hapus',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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

// ─── Hero Section ───────────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  final String name;
  final List<ChildModel> children;
  final String? activeChildId;
  final ValueChanged<String> onChildTap;
  final VoidCallback onAddChild;

  const _HeroSection({
    required this.name,
    required this.children,
    required this.activeChildId,
    required this.onChildTap,
    required this.onAddChild,
  });

  @override
  Widget build(BuildContext context) {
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
          // Abstract decorative blobs
          Positioned(
            top: 60,
            right: -30,
            child: _Blob(
              size: 180,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
          Positioned(
            top: 90,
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

          // Content
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_R.lg, _R.sm, _R.lg, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting row
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(
                                      _R.pill,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFF69F0AE),
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'AKTIF SEKARANG',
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
                              ],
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

                  const SizedBox(height: 20),

                  // Child chips
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ...children.map((child) {
                          final sel = child.id == activeChildId;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => onChildTap(child.id),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 0,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      sel
                                          ? Colors.white
                                          : Colors.white.withValues(
                                            alpha: 0.12,
                                          ),
                                  borderRadius: BorderRadius.circular(_R.pill),
                                  border: Border.all(
                                    color:
                                        sel
                                            ? Colors.white
                                            : Colors.white.withValues(
                                              alpha: 0.25,
                                            ),
                                    width: sel ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 22,
                                      height: 22,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color:
                                            sel
                                                ? _Palette.rose100
                                                : Colors.white.withValues(
                                                  alpha: 0.2,
                                                ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          child.name.isNotEmpty
                                              ? child.name[0].toUpperCase()
                                              : '?',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color:
                                                sel
                                                    ? _Palette.rose800
                                                    : Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      child.name,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            sel
                                                ? _Palette.rose800
                                                : Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        // Add child button
                        GestureDetector(
                          onTap: onAddChild,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.12),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                                style: BorderStyle.solid,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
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

// Decorative blob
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

// ─── Child Content Section ──────────────────────────────────────────────────
class _ChildContentSection extends ConsumerWidget {
  final String childId;
  final ValueChanged<String> onEdit;
  final ValueChanged<ChildModel> onDelete;

  const _ChildContentSection({
    required this.childId,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider(childId));
    final kpspAsync = ref.watch(kpspResultProvider(childId));

    return summaryAsync.when(
      loading: () => const _BodySkeleton(),
      error: (e, _) => Text('Error: $e'),
      data: (summary) {
        if (summary == null) return const SizedBox();
        final child = summary['child'] as ChildModel;
        final hasRecord = summary['hasRecord'] as bool;
        final status = summary['weightStatus'] as String?;
        final latest = hasRecord ? summary['latest'] : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Active child card
            _ActiveChildCard(
              child: child,
              statusLabel: status ?? 'MENUNGGU PENGUKURAN',
              onEdit: () => onEdit(child.id),
              onDelete: () => onDelete(child),
            ),
            if (hasRecord) ...[
              const SizedBox(height: 16),
              _MetricRow(latest: latest, kpspAsync: kpspAsync),
            ],
          ],
        );
      },
    );
  }
}

// ─── Active Child Card ───────────────────────────────────────────────────────
class _ActiveChildCard extends StatelessWidget {
  final ChildModel child;
  final String statusLabel;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActiveChildCard({
    required this.child,
    required this.statusLabel,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isWaiting = statusLabel == 'MENUNGGU PENGUKURAN';

    return Container(
      decoration: BoxDecoration(
        color: _Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _Palette.rose100),
        boxShadow: [
          BoxShadow(
            color: _Palette.rose600.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Photo / Avatar
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child:
                      child.photoUrl != null && child.photoUrl!.isNotEmpty
                          ? Image.network(
                            child.photoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint('Error loading child photo: $error');
                              debugPrint('Photo URL: ${child.photoUrl}');
                              return _avatarFallback(child);
                            },
                            loadingBuilder: (context, widget, loadingProgress) {
                              if (loadingProgress == null) return widget;
                              return Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress
                                                  .cumulativeBytesLoaded /
                                              loadingProgress
                                                  .expectedTotalBytes!
                                          : null,
                                  strokeWidth: 2,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        _Palette.rose600,
                                      ),
                                ),
                              );
                            },
                          )
                          : _avatarFallback(child),
                ),
              ),
              // Online dot
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF69F0AE),
                    border: Border.all(color: _Palette.surface, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  child.name,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _Palette.ink900,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.cake_rounded, size: 12, color: _Palette.ink300),
                    const SizedBox(width: 4),
                    Text(
                      '${child.ageMonths} bulan',
                      style: TextStyle(
                        fontSize: 12,
                        color: _Palette.ink300,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                // Status pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isWaiting ? _Palette.amberBg : _Palette.emeraldBg,
                    borderRadius: BorderRadius.circular(_R.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isWaiting ? _Palette.amber : _Palette.emerald,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                            color:
                                isWaiting
                                    ? const Color(0xFFE65100)
                                    : const Color(0xFF00695C),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Action buttons
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ActionBtn(
                icon: Icons.edit_rounded,
                bg: _Palette.rose50,
                color: _Palette.rose600,
                onTap: onEdit,
              ),
              const SizedBox(height: 8),
              _ActionBtn(
                icon: Icons.delete_outline_rounded,
                bg: const Color(0xFFFFEBEE),
                color: const Color(0xFFE53935),
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _avatarFallback(ChildModel child) {
    final initials =
        child.name.isNotEmpty
            ? child.name
                .trim()
                .split(' ')
                .take(2)
                .map((w) => w[0])
                .join()
                .toUpperCase()
            : '?';
    return Container(
      color: _Palette.rose100,
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: _Palette.rose800,
          ),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.bg,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(_R.sm),
      ),
      child: Icon(icon, color: color, size: 16),
    ),
  );
}

// ─── Metric Row ──────────────────────────────────────────────────────────────
class _MetricRow extends StatelessWidget {
  final dynamic latest;
  final AsyncValue<KpspResultModel?> kpspAsync;

  const _MetricRow({required this.latest, required this.kpspAsync});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MetricCard(
            icon: Icons.monitor_weight_outlined,
            iconColor: _Palette.rose600,
            iconBg: _Palette.rose50,
            label: 'Berat Badan',
            value: '${latest?.weightKg ?? 0} kg',
            badge: 'TERBARU',
            badgeColor: _Palette.emerald,
            badgeBg: _Palette.emeraldBg,
            sparkColor: _Palette.rose600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: kpspAsync.when(
            data:
                (kpsp) => _MetricCard(
                  icon: Icons.psychology_outlined,
                  iconColor: _Palette.violet500,
                  iconBg: _Palette.violet100,
                  label: 'KPSP Score',
                  value: kpsp != null ? '${kpsp.score}/10' : '—',
                  badge: kpsp?.interpretation.label ?? 'BELUM ISI',
                  badgeColor: _Palette.violet500,
                  badgeBg: _Palette.violet100,
                  sparkColor: _Palette.violet500,
                ),
            loading: () => const SkeletonCard(height: 150),
            error: (_, __) => const SizedBox(),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;
  final String badge;
  final Color badgeColor;
  final Color badgeBg;
  final Color sparkColor;

  const _MetricCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.badge,
    required this.badgeColor,
    required this.badgeBg,
    required this.sparkColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _Palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _Palette.rose100),
        boxShadow: [
          BoxShadow(
            color: _Palette.rose600.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 3),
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
                  color: iconBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(_R.pill),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                    letterSpacing: 0.4,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: _Palette.ink300,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _Palette.ink900,
              letterSpacing: -0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 28,
            child: CustomPaint(
              painter: _SparklinePainter(color: sparkColor),
              size: const Size(double.infinity, 28),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Menu Section ────────────────────────────────────────────────────────────
class _MenuSection extends StatelessWidget {
  final String? selectedChildId;
  final VoidCallback onRequireChild;

  const _MenuSection({
    required this.selectedChildId,
    required this.onRequireChild,
  });

  @override
  Widget build(BuildContext context) {
    void guard(VoidCallback fn) {
      if (selectedChildId == null) {
        onRequireChild();
        return;
      }
      fn();
    }

    final items = [
      _MenuItem(
        icon: Icons.edit_note_rounded,
        label: 'Input\nData',
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6BB0), Color(0xFFE91E8C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => guard(() => context.push(Routes.growthInput)),
      ),
      _MenuItem(
        icon: Icons.show_chart_rounded,
        label: 'Grafik\nTumbuh',
        gradient: const LinearGradient(
          colors: [Color(0xFF7E57C2), Color(0xFF512DA8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => guard(() => context.push(Routes.growthChart)),
      ),
      _MenuItem(
        icon: Icons.fact_check_outlined,
        label: 'Isi\nKPSP',
        gradient: const LinearGradient(
          colors: [Color(0xFF26C6DA), Color(0xFF00838F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => guard(() => context.push(Routes.kpsp)),
      ),
      _MenuItem(
        icon: Icons.lightbulb_outline_rounded,
        label: 'Hasil &\nSaran',
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFF57C00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        onTap: () => guard(() => context.push(Routes.result)),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: _Palette.rose600,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'LAYANAN UTAMA',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _Palette.ink600,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.1,
          children: items.map((item) => _MenuCardWidget(item: item)).toList(),
        ),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Gradient gradient;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.gradient,
    required this.onTap,
  });
}

class _MenuCardWidget extends StatefulWidget {
  final _MenuItem item;
  const _MenuCardWidget({required this.item});

  @override
  State<_MenuCardWidget> createState() => _MenuCardWidgetState();
}

class _MenuCardWidgetState extends State<_MenuCardWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.item.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            gradient: widget.item.gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (widget.item.gradient as LinearGradient).colors.last
                    .withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.item.icon, color: Colors.white, size: 24),
              ),
              const Spacer(),
              Text(
                widget.item.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    'Buka',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white.withValues(alpha: 0.7),
                    size: 11,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────
class _EmptyChildState extends StatelessWidget {
  const _EmptyChildState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'Belum ada data anak',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _Palette.ink900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tambah anak pertamamu untuk mulai\nmemantau tumbuh kembangnya.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _Palette.ink300, height: 1.5),
          ),
        ],
      ),
    );
  }
}

// ─── Skeleton Loaders ────────────────────────────────────────────────────────
class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();
  @override
  Widget build(BuildContext context) => const SkeletonCard(height: 200);
}

class _BodySkeleton extends StatelessWidget {
  const _BodySkeleton();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [
        SkeletonCard(height: 120),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: SkeletonCard(height: 150)),
            SizedBox(width: 12),
            Expanded(child: SkeletonCard(height: 150)),
          ],
        ),
      ],
    ),
  );
}

// ─── Sparkline Painter ──────────────────────────────────────────────────────
class _SparklinePainter extends CustomPainter {
  final Color color;
  const _SparklinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Fill area under sparkline
    final fillPaint =
        Paint()
          ..color = color.withValues(alpha: 0.08)
          ..style = PaintingStyle.fill;

    final linePaint =
        Paint()
          ..color = color.withValues(alpha: 0.85)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

    final pts = [
      Offset(0, size.height * 0.85),
      Offset(size.width * 0.2, size.height * 0.65),
      Offset(size.width * 0.4, size.height * 0.75),
      Offset(size.width * 0.6, size.height * 0.45),
      Offset(size.width * 0.8, size.height * 0.30),
      Offset(size.width, size.height * 0.38),
    ];

    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      final cp = Offset(
        (pts[i - 1].dx + pts[i].dx) / 2,
        (pts[i - 1].dy + pts[i].dy) / 2,
      );
      path.quadraticBezierTo(pts[i - 1].dx, pts[i - 1].dy, cp.dx, cp.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);

    // Fill
    final fillPath =
        Path.from(path)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
    canvas.drawPath(fillPath, fillPaint);

    // Line
    canvas.drawPath(path, linePaint);

    // Endpoint dot
    canvas.drawCircle(pts.last, 3.5, Paint()..color = color);
    canvas.drawCircle(
      pts.last,
      3.5,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.color != color;
}
