// dashboard_screen.dart — Complete with all new sections
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/constants/location_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/models/growth_data_model.dart';
import '../../../../shared/models/kpsp_result_model.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';

// ─── Design Tokens ──────────────────────────────────────────────────────────
class _Palette {
  static const rose900 = Color(0xFF880E4F);
  static const rose800 = Color(0xFFAD1457);
  static const rose600 = Color(0xFFE91E8C);
  static const rose500 = Color(0xFFF06292);
  static const rose200 = Color(0xFFF48FB1);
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
                  // ── Hero ─────────────────────────────────────────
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

                  // ── Body ─────────────────────────────────────────
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(_R.md, 0, _R.md, 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // ── Child section ──────────────────────────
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

                        const SizedBox(height: _R.lg),

                        // ── Child List (Vertical) ─────────────────────────────────────
                        _ChildrenListSection(
                          children: children,
                          onChildTap:
                              (childId) => context.push('/child/$childId'),
                          onAddChild: () => context.push(Routes.childForm),
                        ),

                        const SizedBox(height: _R.lg),

                        // ── Tips Hari Ini ──────────────────────────
                        const _TipsHariIniCard(),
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

  // ── AppBar ─────────────────────────────────────────────────────────────────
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
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.15),
                border: Border.all(
                  color: Colors.white.withOpacity(0.35),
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
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {},
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.12),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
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
        content: const Text(
          'Silakan pilih atau tambah data anak terlebih dahulu',
        ),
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
      barrierColor: Colors.black.withOpacity(0.4),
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

// ─── Hero Section ────────────────────────────────────────────────────────────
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
          Positioned(
            top: 60,
            right: -30,
            child: _Blob(size: 180, color: Colors.white.withOpacity(0.05)),
          ),
          Positioned(
            top: 90,
            right: 40,
            child: _Blob(size: 90, color: _Palette.rose600.withOpacity(0.35)),
          ),
          Positioned(
            bottom: 10,
            left: -20,
            child: _Blob(size: 130, color: Colors.white.withOpacity(0.04)),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(_R.lg, _R.sm, _R.lg, 28),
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
                                color: Colors.white.withOpacity(0.15),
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
                                      color: Color(0xFF69F0AE),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'AKTIF SEKARANG',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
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
                                color: Colors.white.withOpacity(0.7),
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
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      sel
                                          ? Colors.white
                                          : Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(_R.pill),
                                  border: Border.all(
                                    color:
                                        sel
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.25),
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
                                                : Colors.white.withOpacity(0.2),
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
                        GestureDetector(
                          onTap: onAddChild,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.35),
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

// ─── Child Content Section ───────────────────────────────────────────────────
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
    final historyAsync = ref.watch(growthHistoryProvider(childId));

    return summaryAsync.when(
      loading: () => const _BodySkeleton(),
      error: (e, _) => Text('Error: $e'),
      data: (summary) {
        if (summary == null) return const SizedBox();
        final child = summary['child'] as ChildModel;
        final hasRecord = summary['hasRecord'] as bool;
        final status = summary['weightStatus'] as String?;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            _ActiveChildCard(
              child: child,
              statusLabel: status ?? 'MENUNGGU PENGUKURAN',
              onEdit: () => onEdit(child.id),
              onDelete: () => onDelete(child),
            ),
            const SizedBox(height: 16),
            // ── Grafik Berat Badan ─────────────────────────
            _WeightChartCard(historyAsync: historyAsync),
            const SizedBox(height: 12),
            // ── Ringkasan KPSP ────────────────────────────
            _KpspSummaryCard(kpspAsync: kpspAsync, hasRecord: hasRecord),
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
            color: _Palette.rose600.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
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
                            errorBuilder:
                                (_, __, ___) => _avatarFallback(child),
                            loadingBuilder: (_, widget, progress) {
                              if (progress == null) return widget;
                              return Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  value:
                                      progress.expectedTotalBytes != null
                                          ? progress.cumulativeBytesLoaded /
                                              progress.expectedTotalBytes!
                                          : null,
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

// ─── Weight Chart Card ───────────────────────────────────────────────────────
class _WeightChartCard extends StatelessWidget {
  final AsyncValue<List<GrowthDataModel>> historyAsync;
  const _WeightChartCard({required this.historyAsync});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _Palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _Palette.rose100),
        boxShadow: [
          BoxShadow(
            color: _Palette.rose600.withOpacity(0.07),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _Palette.rose50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.monitor_weight_outlined,
                  color: _Palette.rose600,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GRAFIK BERAT BADAN',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: _Palette.ink300,
                        letterSpacing: 0.8,
                      ),
                    ),
                    Text(
                      'Perkembangan berat badan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _Palette.ink900,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _Palette.emeraldBg,
                  borderRadius: BorderRadius.circular(_R.pill),
                ),
                child: const Text(
                  'HISTORIS',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    color: _Palette.emerald,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          historyAsync.when(
            loading: () => const SkeletonCard(height: 130),
            error: (_, __) => const SizedBox(height: 130),
            data: (history) {
              if (history.isEmpty) {
                return SizedBox(
                  height: 130,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 36,
                          color: _Palette.rose200,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Belum ada data pengukuran',
                          style: TextStyle(
                            fontSize: 13,
                            color: _Palette.ink300,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              // Sort by date ascending
              final sorted = List<GrowthDataModel>.from(history)
                ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
              return SizedBox(
                height: 160,
                child: CustomPaint(
                  painter: _WeightLinePainter(
                    data: sorted,
                    color: _Palette.rose600,
                  ),
                  child: const SizedBox.expand(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── KPSP Summary Card ───────────────────────────────────────────────────────
class _KpspSummaryCard extends StatelessWidget {
  final AsyncValue<KpspResultModel?> kpspAsync;
  final bool hasRecord;
  const _KpspSummaryCard({
    required this.kpspAsync,
    required this.hasRecord,
  });

  @override
  Widget build(BuildContext context) {
    return kpspAsync.when(
      loading: () => const SkeletonCard(height: 100),
      error: (_, __) => const SizedBox(),
      data: (kpsp) {
        final score = kpsp?.score ?? 0;
        final total = 10;
        final ratio = score / total;
        final label = kpsp?.interpretation.label ?? 'BELUM ISI';
        final isGood = kpsp != null && score >= 7;
        final accentColor =
            kpsp == null
                ? _Palette.ink300
                : (isGood ? _Palette.emerald : _Palette.amber);
        final accentBg =
            kpsp == null
                ? const Color(0xFFF5F5F5)
                : (isGood ? _Palette.emeraldBg : _Palette.amberBg);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _Palette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _Palette.violet100),
            boxShadow: [
              BoxShadow(
                color: _Palette.violet500.withOpacity(0.07),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _Palette.violet100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.psychology_outlined,
                      color: _Palette.violet500,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KPSP SCORE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: _Palette.ink300,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          'Perkembangan anak',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _Palette.ink900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accentBg,
                      borderRadius: BorderRadius.circular(_R.pill),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    kpsp != null ? '$score' : '—',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: accentColor,
                      letterSpacing: -1,
                      height: 1,
                    ),
                  ),
                  if (kpsp != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        '/$total',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: _Palette.ink300,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  // Visual progress bar
                  if (kpsp != null)
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(ratio * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              backgroundColor: accentBg,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(accentColor),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              total,
                              (i) => Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      i < score
                                          ? accentColor
                                          : accentBg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (kpsp == null) ...[
                const SizedBox(height: 8),
                Text(
                  'Belum ada data KPSP. Isi kuesioner perkembangan anak sekarang.',
                  style: TextStyle(
                    fontSize: 12,
                    color: _Palette.ink300,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ─── Weight Line Painter ─────────────────────────────────────────────────────
class _WeightLinePainter extends CustomPainter {
  final List<GrowthDataModel> data;
  final Color color;
  const _WeightLinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final weights = data.map((d) => d.weightKg).toList();
    final minW = weights.reduce(math.min);
    final maxW = weights.reduce(math.max);
    final range = (maxW - minW).clamp(0.5, double.infinity);
    final padV = size.height * 0.15;
    final padH = 12.0;
    final chartH = size.height - padV * 2;
    final chartW = size.width - padH * 2;
    final stepX = data.length > 1 ? chartW / (data.length - 1) : 0.0;

    Offset toOffset(int i) {
      final x = padH + i * stepX;
      final norm = maxW == minW ? 0.5 : (weights[i] - minW) / range;
      final y = padV + chartH * (1 - norm);
      return Offset(x, y);
    }

    // Draw grid lines
    final gridPaint =
        Paint()
          ..color = color.withOpacity(0.07)
          ..strokeWidth = 1;
    for (int i = 0; i <= 4; i++) {
      final y = padV + chartH * i / 4;
      canvas.drawLine(Offset(padH, y), Offset(size.width - padH, y), gridPaint);
    }

    // Build path
    final pts = List.generate(data.length, toOffset);
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (int i = 1; i < pts.length; i++) {
      final cp1 = Offset((pts[i - 1].dx + pts[i].dx) / 2, pts[i - 1].dy);
      final cp2 = Offset((pts[i - 1].dx + pts[i].dx) / 2, pts[i].dy);
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, pts[i].dx, pts[i].dy);
    }

    // Fill gradient
    final fillPath =
        Path.from(path)
          ..lineTo(pts.last.dx, size.height)
          ..lineTo(pts.first.dx, size.height)
          ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withOpacity(0.18), color.withOpacity(0.0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill,
    );

    // Draw line
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Draw dots + labels
    final dotFill = Paint()..color = color;
    final dotBorder =
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;
    final labelStyle = TextStyle(
      fontSize: 8,
      fontWeight: FontWeight.w700,
      color: color,
    );
    for (int i = 0; i < pts.length; i++) {
      canvas.drawCircle(pts[i], 4, dotFill);
      canvas.drawCircle(pts[i], 4, dotBorder);
      // Weight label
      final tp = TextPainter(
        text: TextSpan(text: '${weights[i]}kg', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(pts[i].dx - tp.width / 2, pts[i].dy - tp.height - 5),
      );
    }

    // Month labels at bottom
    final monthStyle = TextStyle(
      fontSize: 7.5,
      color: const Color(0xFFB08090),
      fontWeight: FontWeight.w600,
    );
    for (int i = 0; i < data.length; i++) {
      final d = data[i].measuredAt;
      final label = '${d.day}/${d.month}';
      final tp = TextPainter(
        text: TextSpan(text: label, style: monthStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(pts[i].dx - tp.width / 2, size.height - tp.height),
      );
    }
  }

  @override
  bool shouldRepaint(_WeightLinePainter old) => old.data != data;
}

// ─── Children List Section (Vertical) ─────────────────────────────────────
class _ChildrenListSection extends StatelessWidget {
  final List<ChildModel> children;
  final ValueChanged<String> onChildTap;
  final VoidCallback onAddChild;

  const _ChildrenListSection({
    required this.children,
    required this.onChildTap,
    required this.onAddChild,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(label: 'ANAKKU', accentColor: _Palette.rose600),
        const SizedBox(height: 14),
        // Vertical list of children
        ...children.map(
          (child) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ChildVerticalCard(
              child: child,
              onTap: () => onChildTap(child.id),
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Add child button
        GestureDetector(
          onTap: onAddChild,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _Palette.rose100.withOpacity(0.5),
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
                  'Tambah Data Anak',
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
    );
  }
}

class _ChildVerticalCard extends StatelessWidget {
  final ChildModel child;
  final VoidCallback onTap;

  const _ChildVerticalCard({required this.child, required this.onTap});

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
              color: _Palette.rose600.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    child.name.isNotEmpty ? child.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _Palette.ink900,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Usia ${child.ageMonths} bulan',
                      style: TextStyle(fontSize: 13, color: _Palette.ink300),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: _Palette.rose200,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Menu Section ─────────────────────────────────────────────────────────────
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
        _SectionHeader(label: 'LAYANAN UTAMA', accentColor: _Palette.rose600),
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
                    .withOpacity(0.3),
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
                  color: Colors.white.withOpacity(0.2),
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
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white.withOpacity(0.7),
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

// ══════════════════════════════════════════════════════════════════════════════
// SECTION BARU 1 — Tips Hari Ini
// ══════════════════════════════════════════════════════════════════════════════
class _TipsHariIniCard extends StatefulWidget {
  const _TipsHariIniCard();
  @override
  State<_TipsHariIniCard> createState() => _TipsHariIniCardState();
}

class _TipsHariIniCardState extends State<_TipsHariIniCard> {
  int _idx = 0;

  static const _tips = [
    _Tip(
      tag: 'Gizi',
      tagColor: Color(0xFF00897B),
      tagBg: Color(0xFFE0F2F1),
      title: 'Protein Hewani untuk Cegah Stunting',
      body:
          'Berikan telur, daging, atau ikan setiap hari mulai usia 6 bulan untuk mendukung pertumbuhan optimal.',
      icon: Icons.egg_alt_rounded,
    ),
    _Tip(
      tag: 'Imunisasi',
      tagColor: Color(0xFF7B1FA2),
      tagBg: Color(0xFFF3E5F5),
      title: 'Jadwal Imunisasi Tepat Waktu',
      body:
          'Imunisasi melindungi anak dari penyakit berbahaya. Pantau jadwal di buku KIA dan jangan sampai terlewat.',
      icon: Icons.vaccines_rounded,
    ),
    _Tip(
      tag: 'Perkembangan',
      tagColor: Color(0xFFE91E8C),
      tagBg: Color(0xFFFCE4EC),
      title: 'Ajak Bicara Sejak Dini',
      body:
          'Bayi yang sering diajak bicara dan dibacakan buku cenderung memiliki perkembangan bahasa yang lebih baik.',
      icon: Icons.record_voice_over_rounded,
    ),
    _Tip(
      tag: 'Hygiene',
      tagColor: Color(0xFF1565C0),
      tagBg: Color(0xFFE3F2FD),
      title: 'Cuci Tangan Sebelum Menyuapi',
      body:
          'Selalu cuci tangan dengan sabun sebelum menyiapkan dan memberikan makanan kepada bayi.',
      icon: Icons.clean_hands_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tip = _tips[_idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          label: 'TIPS HARI INI',
          accentColor: Color(0xFF1A0A12),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: () => setState(() => _idx = (_idx + 1) % _tips.length),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A0A12),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF880E4F).withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: -10,
                  child: Icon(
                    tip.icon,
                    size: 90,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
                Column(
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
                            color: tip.tagBg,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            tip.tag.toUpperCase(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: tip.tagColor,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Tips ${_idx + 1}/${_tips.length}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.4),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.touch_app_rounded,
                          size: 12,
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tip.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.25,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tip.body,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withOpacity(0.65),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        ...List.generate(
                          _tips.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: i == _idx ? 20 : 5,
                            height: 5,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color:
                                  i == _idx
                                      ? const Color(0xFFE91E8C)
                                      : Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Ketuk untuk tip berikutnya',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Tip {
  final String tag, title, body;
  final Color tagColor, tagBg;
  final IconData icon;
  const _Tip({
    required this.tag,
    required this.tagColor,
    required this.tagBg,
    required this.title,
    required this.body,
    required this.icon,
  });
}

// ══════════════════════════════════════════════════════════════════════════════
// SECTION BARU 2 — Menu Gizi Seimbang
// ══════════════════════════════════════════════════════════════════════════════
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
            border: Border.all(color: group.color.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: group.color.withOpacity(0.15),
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
                        color: group.color.withOpacity(0.75),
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
                  color: group.color.withOpacity(0.4),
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
                  color: group.color.withOpacity(0.06),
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

// ══════════════════════════════════════════════════════════════════════════════
// SECTION BARU 3 — Panduan MPASI
// ══════════════════════════════════════════════════════════════════════════════
class _MpasiGuideSection extends StatelessWidget {
  const _MpasiGuideSection();

  static const _guides = [
    _MpasiCard(
      stage: '6 Bulan',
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
      stage: '9 Bulan',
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
      stage: '12 Bulan',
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
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          label: 'PANDUAN RESEP MPASI',
          accentColor: Color(0xFFE91E8C),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 290,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _guides.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) => _MpasiCardWidget(card: _guides[i]),
          ),
        ),
      ],
    );
  }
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
          border: Border.all(color: c.color.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: c.color.withOpacity(0.08),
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

// ══════════════════════════════════════════════════════════════════════════════
// SECTION BARU 4 — Puskesmas / Posyandu
// ══════════════════════════════════════════════════════════════════════════════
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
            border: Border.all(color: const Color(0xFFFFCC02).withOpacity(0.4)),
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
        border: Border.all(color: data.color.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: data.color.withOpacity(0.06),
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

// ─── Shared Section Header ────────────────────────────────────────────────────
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

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyChildState extends StatelessWidget {
  const _EmptyChildState();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: _R.md),
      padding: const EdgeInsets.all(_R.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFFAD1457), const Color(0xFFE91E8C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(_R.lg),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E8C).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.child_care_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: _R.md),
          const Text(
            'Selamat Datang!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tambah data anak pertamamu untuk mulai\nmemantau tumbuh kembangnya.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: _R.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_R.md),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_circle_rounded,
                  color: Color(0xFFE91E8C),
                  size: 22,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Tambah Data Anak Sekarang',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFE91E8C),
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

// ─── Skeleton Loaders ─────────────────────────────────────────────────────────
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

// ─── Sparkline Painter ────────────────────────────────────────────────────────
class _SparklinePainter extends CustomPainter {
  final Color color;
  const _SparklinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint =
        Paint()
          ..color = color.withOpacity(0.08)
          ..style = PaintingStyle.fill;
    final linePaint =
        Paint()
          ..color = color.withOpacity(0.85)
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

    final fillPath =
        Path.from(path)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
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
