
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart' as pp;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/firebase/firestore_schema.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../shared/widgets/app_footer.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_provider.dart';
import '../../../../core/location/location_service.dart';

const _statusOptions = [
  'Semua Status',
  'Gizi Baik',
  'Gizi Kurang',
  'Gizi Buruk',
  'Berisiko Gizi Lebih',
  'Gizi Lebih',
  'Obesitas',
  'Belum Diukur',
];

const _navItems = [
  (Icons.dashboard_rounded, 'Dashboard'),
  (Icons.insights_rounded, 'Statistik'),
  (Icons.assessment_rounded, 'Laporan'),
];

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenV2State();
}

class _AdminDashboardScreenV2State extends ConsumerState<AdminDashboardScreen>
    with TickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  String _filterStatus = 'Semua Status';
  String _filterCity = 'Semua Kota';
  String _sortBy = 'newest';
  String _filterProvince = 'Semua Provinsi';
  String _filterKecamatan = 'Semua Kecamatan';
  String _filterKelurahan = 'Semua Kelurahan/Desa';
  int _navIdx = 0;
  bool _exporting = false;
  int _currentPage = 0;
  static const _kPageSize = 10;
  late AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('🔵 [AdminDashboard] Initializing provider...');
      ref.read(adminChildrenProvider);
      _checkUserData();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
  }

  void _checkUserData() {
    Future.microtask(() async {
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          debugPrint('🔴 [AdminDashboard] No user logged in');
          if (mounted) context.go(Routes.welcome);
          return;
        }

        final doc = await FirebaseFirestore.instance
            .collection(FirestoreSchema.users)
            .doc(user.uid)
            .get(const GetOptions(source: Source.serverAndCache));

        if (!mounted) return;

        if (!doc.exists) {
          await FirebaseAuth.instance.signOut();
          if (mounted) context.go(Routes.welcome);
          return;
        }

      final role = doc.data()?[FirestoreSchema.fRole] as String? ?? 'parent';
      if (role != 'admin') {
        if (mounted) context.go(Routes.dashboard);
      }
    } catch (e) {
      debugPrint('🔴 [AdminDashboard] Error checking user data: $e');
    }
  });
}

  List<AdminChildEntry> _applyClientFilters(List<AdminChildEntry> allEntries) {
    final filtered = allEntries.where((entry) {
      final searchQuery = _searchCtrl.text.toLowerCase();
      if (searchQuery.isNotEmpty) {
        final matchName = entry.childName.toLowerCase().contains(searchQuery);
        final matchParent = entry.parentName.toLowerCase().contains(
          searchQuery,
        );
        if (!matchName && !matchParent) return false;
      }

      if (_filterStatus != 'Semua Status') {
        if (entry.bbtbLabel != _filterStatus) return false;
      }

      if (_filterProvince != 'Semua Provinsi') {
        if (entry.province?.toLowerCase() != _filterProvince.toLowerCase()) return false;
      }

      if (_filterCity != 'Semua Kota') {
        if (entry.city?.toLowerCase() != _filterCity.toLowerCase()) return false;
      }

      if (_filterKecamatan != 'Semua Kecamatan') {
        if (entry.kecamatan?.toLowerCase() != _filterKecamatan.toLowerCase()) return false;
      }

      if (_filterKelurahan != 'Semua Kelurahan/Desa') {
        if (entry.kelurahan?.toLowerCase() != _filterKelurahan.toLowerCase()) return false;
      }

      return true;
    }).toList();

    final sortedList = List<AdminChildEntry>.from(filtered);
    if (_sortBy == 'oldest') {
      sortedList.sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        if (aTime != null && bTime != null) return aTime.compareTo(bTime);
        return 0;
      });
    } else {
      sortedList.sort((a, b) {
        final aTime = a.createdAt;
        final bTime = b.createdAt;
        if (aTime != null && bTime != null) return bTime.compareTo(aTime);
        return 0;
      });
    }
    return sortedList;
  }

  bool get _hasActiveFilter =>
      _filterStatus != 'Semua Status' ||
      _filterProvince != 'Semua Provinsi' ||
      _filterCity != 'Semua Kota' ||
      _filterKecamatan != 'Semua Kecamatan' ||
      _filterKelurahan != 'Semua Kelurahan/Desa' ||
      _searchCtrl.text.isNotEmpty;

  void _resetFilters() {
    setState(() {
      _filterStatus = 'Semua Status';
      _filterProvince = 'Semua Provinsi';
      _filterCity = 'Semua Kota';
      _filterKecamatan = 'Semua Kecamatan';
      _filterKelurahan = 'Semua Kelurahan/Desa';
      _sortBy = 'newest';
      _searchCtrl.clear();
      _currentPage = 0;
    });
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.primary, size: 28),
            SizedBox(width: 12),
            Text('Logout', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          'Apakah Anda yakin ingin keluar dari akun admin?',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await FirebaseAuth.instance.signOut();
              if (context.mounted) context.go(Routes.welcome);
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final entries = _applyClientFilters(ref.read(adminChildrenProvider).entries);
      if (entries.isEmpty) {
        _showSnack('Tidak ada data untuk diekspor');
        return;
      }
      final bytes = await ref.read(adminRepositoryProvider).exportPdf(entries);
      final dir = await pp.getTemporaryDirectory();
      final file = File('${dir.path}/laporan_growmon.pdf');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Laporan Data Anak Growmon');
    } catch (e) {
      _showSnack('Gagal export PDF. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportExcel() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final entries = _applyClientFilters(ref.read(adminChildrenProvider).entries);
      if (entries.isEmpty) {
        _showSnack('Tidak ada data untuk diekspor');
        return;
      }
      final bytes = await ref
          .read(adminRepositoryProvider)
          .exportExcel(entries);
      final dir = await pp.getTemporaryDirectory();
      final file = File('${dir.path}/data_anak_growmon.xlsx');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Data Anak Growmon');
    } catch (e) {
      _showSnack('Gagal export Excel. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminChildrenProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F0F4),
      appBar: AppBar(
        systemOverlayStyle: SystemUiOverlayStyle.light,
        toolbarHeight: 70,
        backgroundColor: AppColors.primary,
        elevation: 0,
        scrolledUnderElevation: 4,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: AppColors.primary,
        automaticallyImplyLeading: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Text(
            'Growmon Admin',
            style: AppTypography.headlineLarge.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
        ),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
              ),
            ),
          Container(
            margin: const EdgeInsets.only(right: 8.0),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: IconButton(
              onPressed: () => _showLogoutDialog(context),
              icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
              tooltip: 'Logout',
              style: IconButton.styleFrom(
                padding: const EdgeInsets.all(10),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _navIdx,
        children: [
          _buildDashboardBody(adminState),
          _buildStatistikTab(),
          _buildLaporanTab(),
        ],
      ),
      bottomNavigationBar: _buildGlassBottomNav(),
    );
  }

  Widget _buildDashboardBody(AdminListState adminState) {
    final stats = ref.watch(adminStatsProvider);
    final filtered = _applyClientFilters(adminState.entries);
    final totalFiltered = filtered.length;
    final totalPages = totalFiltered == 0 ? 1 : (totalFiltered / _kPageSize).ceil();
    final safePage = _currentPage.clamp(0, (totalPages - 1).clamp(0, 9999));
    final pageEntries = filtered.skip(safePage * _kPageSize).take(_kPageSize).toList();

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        await ref.read(adminChildrenProvider.notifier).refresh();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ringkasan Pertumbuhan', style: AppTypography.displayMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Data terkini seluruh anak per hari ini.', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.xl),

            if (adminState.error != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFB3B3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gagal memuat data',
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF991B1B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            adminState.error!,
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFFB91C1C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => ref.read(adminChildrenProvider.notifier).refresh(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Coba Lagi',
                          style: AppTypography.labelSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            _buildStatCards(stats, adminState.isLoading),
            const SizedBox(height: AppSpacing.xl),
            _buildSearchFilter(),
            const SizedBox(height: AppSpacing.lg),
            _buildTable(
              adminState, pageEntries,
              totalFiltered: totalFiltered,
              currentPage: safePage,
              totalPages: totalPages,
            ),
            const AppFooter(),
          ],
        ),
      ),
    );
  }

  List<String> _userCities() {
    final entries = ref.watch(adminChildrenProvider).entries;
    final cities = entries.map((e) => e.city).whereType<String>().toSet().toList();
    cities.sort();
    return cities;
  }

  Widget _buildStatistikTab() {
    final cities = _userCities();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistik Gizi', style: AppTypography.displayMedium),
          const SizedBox(height: 4),
          Text('Analisis status gizi anak berdasarkan data Growmon',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 20),
          _PieDonutChartWrapper(cities: cities),
          const SizedBox(height: 16),
          _BarStatusPerKota(cities: cities),
          const SizedBox(height: 16),
          _HorizontalBarComparison(cities: cities),
        ],
      ),
    );
  }

  Widget _buildLaporanTab() {
    final stats = ref.watch(adminStatsProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Laporan', style: AppTypography.displayMedium),
          const SizedBox(height: 4),
          Text('Export dan unduh laporan data.', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ringkasan Keseluruhan', style: AppTypography.headlineSmall),
                const SizedBox(height: 16),
                _buildSummaryRow('Total Anak', '${stats.total}', AppColors.textPrimary),
                _buildSummaryRow('Gizi Baik', '${stats.gizibaik}', const Color(0xFF22C55E)),
                _buildSummaryRow('Gizi Kurang', '${stats.gizikurang}', const Color(0xFFF59E0B)),
                _buildSummaryRow('Gizi Buruk', '${stats.giziburuk}', AppColors.primaryDark),
                _buildSummaryRow('Berisiko Gizi Lebih', '${stats.berisikogizilebih}', const Color(0xFFEA580C)),
                _buildSummaryRow('Gizi Lebih', '${stats.gizilebih}', const Color(0xFFE11D48)),
                _buildSummaryRow('Obesitas', '${stats.obesitas}', const Color(0xFF880E4F)),
                _buildSummaryRow('Belum Diukur', '${stats.belumDiukur}', const Color(0xFF9CA3AF)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildExportCard(Icons.picture_as_pdf_rounded, 'Export PDF', 'Unduh laporan PDF', _exportPdf)),
              const SizedBox(width: 12),
              Expanded(child: _buildExportCard(Icons.table_chart_rounded, 'Export Excel', 'Unduh data Excel', _exportExcel)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium),
          Text(value, style: AppTypography.bodyMedium.copyWith(color: color, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildExportCard(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: _exporting ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFFFFF0F4), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.primary.withValues(alpha: 0.3))),
        child: Column(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            Text(title, style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(subtitle, style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }


  /// Glassmorphism bottom navigation bar
  Widget _buildGlassBottomNav() {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.88),
            border: const Border(
              top: BorderSide(color: Color(0x1AF06292), width: 1.2),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFAD2060).withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: List.generate(_navItems.length, (i) {
                  final item = _navItems[i];
                  final active = i == _navIdx;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _navIdx = i),
                      behavior: HitTestBehavior.opaque,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeInOut,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.primary.withValues(alpha: 0.13)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Icon(
                              item.$1,
                              size: 22,
                              color: active
                                  ? AppColors.primary
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 2),
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 10.5,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                              color: active
                                  ? AppColors.primary
                                  : const Color(0xFF94A3B8),
                            ),
                            child: Text(item.$2),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildStatCards(AdminStats stats, bool isLoading) {
    if (isLoading && stats.total == 0) {
      return _buildStatCardsSkeleton();
    }

    final total = stats.total == 0 ? 1 : stats.total;
    final cardData = [
      _StatCardData(icon: Icons.child_care_rounded, label: 'Total Anak', value: stats.total, total: stats.total, gradStart: const Color(0xFF6366F1), gradEnd: const Color(0xFF818CF8)),
      _StatCardData(icon: Icons.check_circle_rounded, label: 'Gizi Baik', value: stats.gizibaik, total: total, gradStart: const Color(0xFF16A34A), gradEnd: const Color(0xFF4ADE80)),
      _StatCardData(icon: Icons.warning_amber_rounded, label: 'Gizi Kurang', value: stats.gizikurang, total: total, gradStart: const Color(0xFFD97706), gradEnd: const Color(0xFFFBBF24)),
      _StatCardData(icon: Icons.heart_broken_rounded, label: 'Gizi Buruk', value: stats.giziburuk, total: total, gradStart: const Color(0xFFDC2626), gradEnd: const Color(0xFFF87171)),
      _StatCardData(icon: Icons.trending_up_rounded, label: 'Berisiko Gizi Lebih', value: stats.berisikogizilebih, total: total, gradStart: const Color(0xFFEA580C), gradEnd: const Color(0xFFF97316)),
      _StatCardData(icon: Icons.trending_up_rounded, label: 'Gizi Lebih', value: stats.gizilebih, total: total, gradStart: const Color(0xFFE11D48), gradEnd: const Color(0xFFFB7185)),
      _StatCardData(icon: Icons.monitor_weight_rounded, label: 'Obesitas', value: stats.obesitas, total: total, gradStart: const Color(0xFF880E4F), gradEnd: const Color(0xFFC2185B)),
      _StatCardData(icon: Icons.help_outline_rounded, label: 'Belum Diukur', value: stats.belumDiukur, total: total, gradStart: const Color(0xFF475569), gradEnd: const Color(0xFF94A3B8)),
    ];

    Widget animCard(int i) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + i * 70),
      curve: Curves.easeOutCubic,
      builder: (_, anim, child) => Transform.translate(
        offset: Offset(0, 14 * (1 - anim)),
        child: Opacity(opacity: anim.clamp(0.0, 1.0), child: child),
      ),
      child: _AnimatedStatCard(data: cardData[i], index: i),
    );

    return Column(
      children: List.generate((cardData.length / 2).ceil(), (rowIdx) {
        final i1 = rowIdx * 2;
        final i2 = i1 + 1;
        return Padding(
          padding: EdgeInsets.only(bottom: rowIdx < (cardData.length / 2).ceil() - 1 ? 10 : 0),
          child: Row(
            children: [
              Expanded(child: animCard(i1)),
              const SizedBox(width: 10),
              i2 < cardData.length
                  ? Expanded(child: animCard(i2))
                  : const Expanded(child: SizedBox()),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatCardsSkeleton() {
    Widget skeletonCard(int index) {
      final gradients = [
        [const Color(0xFF6366F1), const Color(0xFF818CF8)],
        [const Color(0xFF16A34A), const Color(0xFF4ADE80)],
        [const Color(0xFFD97706), const Color(0xFFFBBF24)],
        [const Color(0xFFDC2626), const Color(0xFFF87171)],
        [const Color(0xFFEA580C), const Color(0xFFF97316)],
        [const Color(0xFFE11D48), const Color(0xFFFB7185)],
        [const Color(0xFF880E4F), const Color(0xFFC2185B)],
        [const Color(0xFF475569), const Color(0xFF94A3B8)],
      ];
      final g = gradients[index % gradients.length];

      return Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: g,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: g[0].withValues(alpha: 0.30),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -20,
              right: -16,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.child_care_rounded, color: Colors.white, size: 14),
                    ),
                    const Spacer(),
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 35,
                      height: 16,
                      borderRadius: 4,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 60,
                  height: 26,
                  borderRadius: 4,
                ),
                const SizedBox(height: 2),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 80,
                  height: 10,
                  borderRadius: 4,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(4, (i) {
        final i1 = i * 2;
        final i2 = i1 + 1;
        return Padding(
          padding: EdgeInsets.only(bottom: i < 3 ? 10 : 0),
          child: Row(
            children: [
              Expanded(child: skeletonCard(i1)),
              const SizedBox(width: 10),
              Expanded(child: skeletonCard(i2)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSearchFilter() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _currentPage = 0),
                  decoration: InputDecoration(
                    hintText: 'Cari nama anak atau ibu...',
                    hintStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textHint,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceAlt,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: _hasActiveFilter
                    ? Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Tooltip(
                          message: 'Reset semua filter',
                          child: Material(
                            color: const Color(0xFFFFF1F2),
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: _resetFilters,
                              borderRadius: BorderRadius.circular(12),
                              child: const Padding(
                                padding: EdgeInsets.all(10),
                                child: Icon(
                                  Icons.filter_list_off_rounded,
                                  color: AppColors.error,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          Row(
            children: [
              Expanded(
                child: _DropdownField(
                  value: _filterStatus,
                  items: _statusOptions,
                  onChanged: (v) {
                    setState(() {
                      _filterStatus = v!;
                      _currentPage = 0;
                    });
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DropdownField(
                  value: _sortBy == 'newest' ? 'Terbaru' : 'Terlama',
                  items: const ['Terbaru', 'Terlama'],
                  onChanged: (v) {
                    setState(() {
                      _sortBy = v == 'Terbaru' ? 'newest' : 'oldest';
                      _currentPage = 0;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          GestureDetector(
            onTap: _showRegionFilterBottomSheet,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.pin_drop_rounded,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _filterProvince == 'Semua Provinsi'
                          ? 'Filter Wilayah'
                          : 'Ubah Wilayah (${_getRegionSummary()})',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down,
                    size: 20,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          if (_filterProvince != 'Semua Provinsi') ...[
            const SizedBox(height: AppSpacing.xs),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildRegionChip(
                    _filterProvince,
                    onClear: () => setState(() {
                      _filterProvince = 'Semua Provinsi';
                      _filterCity = 'Semua Kota';
                      _filterKecamatan = 'Semua Kecamatan';
                      _filterKelurahan = 'Semua Kelurahan/Desa';
                      _currentPage = 0;
                    }),
                  ),
                  if (_filterCity != 'Semua Kota') ...[
                    const SizedBox(width: AppSpacing.xs),
                    _buildRegionChip(
                      _filterCity,
                      onClear: () => setState(() {
                        _filterCity = 'Semua Kota';
                        _filterKecamatan = 'Semua Kecamatan';
                        _filterKelurahan = 'Semua Kelurahan/Desa';
                        _currentPage = 0;
                      }),
                    ),
                  ],
                  if (_filterKecamatan != 'Semua Kecamatan') ...[
                    const SizedBox(width: AppSpacing.xs),
                    _buildRegionChip(
                      _filterKecamatan,
                      onClear: () => setState(() {
                        _filterKecamatan = 'Semua Kecamatan';
                        _filterKelurahan = 'Semua Kelurahan/Desa';
                        _currentPage = 0;
                      }),
                    ),
                  ],
                  if (_filterKelurahan != 'Semua Kelurahan/Desa') ...[
                    const SizedBox(width: AppSpacing.xs),
                    _buildRegionChip(
                      _filterKelurahan,
                      onClear: () => setState(() {
                        _filterKelurahan = 'Semua Kelurahan/Desa';
                        _currentPage = 0;
                      }),
                    ),
                  ],
                ],
              ),
            ),
          ],

          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: _hasActiveFilter
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 13,
                          color: AppColors.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Filter aktif — data yang ditampilkan sudah difilter',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textHint,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _getRegionSummary() {
    if (_filterKelurahan != 'Semua Kelurahan/Desa') return _filterKelurahan;
    if (_filterKecamatan != 'Semua Kecamatan') return _filterKecamatan;
    if (_filterCity != 'Semua Kota') return _filterCity;
    if (_filterProvince != 'Semua Provinsi') return _filterProvince;
    return '';
  }

  void _showRegionFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _RegionFilterBottomSheet(
        initialProvince: _filterProvince,
        initialCity: _filterCity,
        initialKecamatan: _filterKecamatan,
        initialKelurahan: _filterKelurahan,
        onApply: (prov, city, kec, kel) {
          setState(() {
            _filterProvince = prov;
            _filterCity = city;
            _filterKecamatan = kec;
            _filterKelurahan = kel;
            _currentPage = 0;
          });
        },
      ),
    );
  }

  Widget _buildRegionChip(String label, {required VoidCallback onClear}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onClear,
            child: const Icon(
              Icons.close,
              size: 14,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(
    AdminListState adminState,
    List<AdminChildEntry> entries, {
    required int totalFiltered,
    required int currentPage,
    required int totalPages,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: AppSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F2),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppRadius.xl),
                topRight: Radius.circular(AppRadius.xl),
              ),
            ),
            child: Text(
              'DATA ANAK TERDAFTAR',
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          if (adminState.isLoading)
            _buildTableSkeleton()
          else if (adminState.error != null && adminState.entries.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      adminState.error!,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed:
                          () =>
                              ref
                                  .read(adminChildrenProvider.notifier)
                                  .refresh(),
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          else if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inbox_rounded,
                      color: AppColors.textHint.withValues(alpha: 0.5),
                      size: 48,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      adminState.entries.isEmpty
                          ? 'Belum ada data anak'
                          : 'Tidak ada data yang sesuai filter',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      adminState.entries.isEmpty
                          ? 'Data akan muncul setelah orang tua\nmenambahkan anak melalui aplikasi.'
                          : 'Coba ubah filter atau reset filter.',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textHint,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...List.generate(
              entries.length,
              (i) => _buildRow(entries[i], i + 1, i.isOdd),
            ),

          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppRadius.xl),
                bottomRight: Radius.circular(AppRadius.xl),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Halaman ${currentPage + 1} dari $totalPages',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$totalFiltered data',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: currentPage > 0
                            ? () => setState(() => _currentPage = currentPage - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded, size: 20),
                        label: const Text('Sebelumnya'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: BorderSide(
                            color: currentPage > 0 ? AppColors.primary : AppColors.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (currentPage < totalPages - 1 || adminState.hasMore) && !adminState.isLoading
                            ? () {
                                if (currentPage < totalPages - 1) {
                                  setState(() => _currentPage = currentPage + 1);
                                } else if (adminState.hasMore) {
                                  ref.read(adminChildrenProvider.notifier).loadMore();
                                  setState(() => _currentPage = currentPage + 1);
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          disabledBackgroundColor: const Color(0xFFE5E7EB),
                          disabledForegroundColor: AppColors.textHint,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              adminState.isLoading ? 'Memuat...' : 'Berikutnya',
                            ),
                            const SizedBox(width: 8),
                            adminState.isLoading
                                ? const SizedBox(
                                    width: 16, height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.chevron_right_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableSkeleton() {
    return Column(children: List.generate(5, (i) => _SkeletonRow(controller: _shimmerCtrl)));
  }

  Widget _buildRow(AdminChildEntry entry, int no, bool isAlt) {
    final isMale = entry.gender.trim().toLowerCase().startsWith('l') || entry.gender.trim().toLowerCase() == 'male';
    final avatarWidget = AvatarUtils.childAvatar(
      ageMonths: entry.ageMonths,
      width: 36,
      height: 36,
      placeholder: Text(
        isMale ? '♂' : '♀',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
    return GestureDetector(
      onTap: () => context.push('/admin/child/${entry.childId}?parentUid=${entry.parentUid}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isAlt ? const Color(0xFFFFF8FA) : Colors.white,
          border: const Border(
            bottom: BorderSide(color: AppColors.border, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2), width: 1.5),
              ),
              child: ClipOval(child: avatarWidget),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.childName,
                          style: AppTypography.bodyMedium.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        isMale ? '♂' : '♀',
                        style: AppTypography.bodyMedium.copyWith(
                          color: isMale
                              ? const Color(0xFF3B82F6)
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Ibu: ${entry.parentName}',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (entry.city != null && entry.city!.isNotEmpty)
                        Text(
                          '📍 ${entry.city}',
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textHint,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '${entry.ageMonths} bln',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(
                        label: entry.bbtbLabel,
                        color: _bbtbColor(entry.weightForHeightStatus),
                        bgColor: _bbtbBgColor(entry.weightForHeightStatus),
                      ),
                      const SizedBox(width: 6),
                      _StatusBadge(
                        label: entry.kpspLabel,
                        color: _kpspColor(entry.kpspInterpretation),
                        bgColor: _kpspBgColor(entry.kpspInterpretation),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _bbtbColor(String? s) => switch (s) {
    'obese' => AppColors.error, // Obesitas - merah
    'overweight' => AppColors.error, // Gizi lebih - merah
    'possibleOverweight' => AppColors.warning, // Berisiko - orange
    'normal' || 'good' => AppColors.success, // Gizi baik - hijau
    'wasted' || 'underweight' => AppColors.warning, // Gizi kurang - orange
    'severelyWasted' || 'severe' => AppColors.error, // Gizi buruk - merah
    _ => AppColors.textHint,
  };
  Color _bbtbBgColor(String? s) => switch (s) {
    'obese' => const Color(0xFFFFE4E6), // Obesitas - merah
    'overweight' => const Color(0xFFFFE4E6), // Gizi lebih - merah
    'possibleOverweight' => const Color(0xFFFFF3E0), // Berisiko - orange
    'normal' || 'good' => const Color(0xFFECFDF5), // Gizi baik - hijau
    'wasted' || 'underweight' => const Color(0xFFFFF3E0), // Gizi kurang - orange
    'severelyWasted' || 'severe' => const Color(0xFFFFE4E6), // Gizi buruk - merah
    _ => const Color(0xFFF3F4F6),
  };
  Color _kpspColor(String? c) => switch (c) {
    'appropriate' || 'Sesuai' || 'S' => AppColors.success,
    'doubtful' || 'Meragukan' || 'M' => AppColors.warning,
    'deviation' || 'Penyimpangan' || 'P' => AppColors.error,
    _ => AppColors.textHint,
  };
  Color _kpspBgColor(String? c) => switch (c) {
    'appropriate' || 'Sesuai' || 'S' => const Color(0xFFECFDF5),
    'doubtful' || 'Meragukan' || 'M' => const Color(0xFFFFFBEB),
    'deviation' || 'Penyimpangan' || 'P' => const Color(0xFFFEE2E2),
    _ => const Color(0xFFF3F4F6),
  };
}

class _StatCardData {
  final IconData icon;
  final String label;
  final int value;
  final int total;
  final Color gradStart;
  final Color gradEnd;

  const _StatCardData({
    required this.icon,
    required this.label,
    required this.value,
    required this.total,
    required this.gradStart,
    required this.gradEnd,
  });
}

class _AnimatedStatCard extends StatelessWidget {
  final _StatCardData data;
  final int index;

  const _AnimatedStatCard({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    final pct = data.total == 0 ? 0.0 : (data.value / data.total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [data.gradStart, data.gradEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: data.gradStart.withValues(alpha: 0.30),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -20,
            right: -16,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(data.icon, color: Colors.white, size: 14),
                  ),
                  const Spacer(),
                  Text(
                    '${(pct * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: data.value),
                duration: Duration(milliseconds: 650 + index * 100),
                curve: Curves.easeOutCubic,
                builder: (_, val, __) => Text(
                  '$val',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                data.label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: pct),
                duration: Duration(milliseconds: 850 + index * 100),
                curve: Curves.easeOutCubic,
                builder: (_, val, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    children: [
                      Container(height: 4, width: double.infinity, color: Colors.white.withValues(alpha: 0.22)),
                      FractionallySizedBox(
                        widthFactor: val,
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: 0.45), blurRadius: 4)],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}



class _PieDonutChart extends StatefulWidget {
  final List<String> cities;

  const _PieDonutChart({required this.cities});

  @override
  State<_PieDonutChart> createState() => _PieDonutChartState();
}

class _PieDonutChartState extends State<_PieDonutChart> {
  static const _keys   = ['good', 'under', 'severe', 'over', 'other'];
  static const _labels = ['Gizi Baik', 'Gizi Kurang', 'Gizi Buruk', 'Gizi Lebih', 'Belum Diukur'];
  static const _colors = [
    Color(0xFF639922),
    Color(0xFFBA7517),
    Color(0xFFE24B4A),
    Color(0xFFD85A30),
    Color(0xFF888780),
  ];

  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final bg = Colors.white;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Komposisi Status Gizi', style: AppTypography.headlineSmall),
          const SizedBox(height: 20),
          AspectRatio(
            aspectRatio: 1.3,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 50,
                centerSpaceColor: Colors.transparent,
                sectionsSpace: 2,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        _touchedIndex = -1;
                      } else {
                        _touchedIndex = response.touchedSection!.touchedSectionIndex;
                      }
                    });
                  },
                ),
                sections: _buildSections(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(_labels.length, (i) {
              return _LegendDot(label: _labels[i], color: _colors[i]);
            }),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections() {
    final entries = _getEntries();
    final total = entries.fold<int>(0, (sum, e) => sum + e['count'] as int);
    if (total == 0) {
      return [
        PieChartSectionData(
          value: 1,
          color: Colors.grey.shade200,
          title: '',
          radius: 65,
        ),
      ];
    }
    return List.generate(_keys.length, (i) {
      final count = entries.fold<int>(0, (sum, e) {
        return sum + (e['key'] == _keys[i] ? e['count'] as int : 0);
      });
      final isTouched = _touchedIndex == i;
      return PieChartSectionData(
        value: count.toDouble(),
        color: _colors[i],
        title: count > 0 ? '${(count / total * 100).toStringAsFixed(1)}%' : '',
        radius: isTouched ? 75 : 65,
        titleStyle: TextStyle(
          fontSize: isTouched ? 13 : 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        titlePositionPercentageOffset: 0.55,
      );
    });
  }

  List<Map<String, dynamic>> _getEntries() {
    return [];
  }
}

class _PieDonutChartWithData extends StatefulWidget {
  final List<String> cities;
  final List<AdminChildEntry> entries;

  const _PieDonutChartWithData({required this.cities, required this.entries});

  @override
  State<_PieDonutChartWithData> createState() => _PieDonutChartWithDataState();
}

class _PieDonutChartWithDataState extends State<_PieDonutChartWithData> {
  static const _keys   = ['good', 'under', 'severe', 'possibleOverweight', 'overweight', 'obese', 'other'];
  static const _labels = ['Gizi Baik', 'Gizi Kurang', 'Gizi Buruk', 'Berisiko Gizi Lebih', 'Gizi Lebih', 'Obesitas', 'Belum Diukur'];
  static const _colors = [
    Color(0xFF639922),
    Color(0xFFBA7517),
    Color(0xFFE24B4A),
    Color(0xFFEA580C),
    Color(0xFFD85A30),
    Color(0xFF880E4F),
    Color(0xFF888780),
  ];

  int _touchedIndex = -1;

  Map<String, int> _counts() {
    final c = <String, int>{
      'good': 0,
      'under': 0,
      'severe': 0,
      'possibleOverweight': 0,
      'overweight': 0,
      'obese': 0,
      'other': 0
    };
    for (final e in widget.entries) {
      switch (e.weightForHeightStatus) {
        case 'normal':
        case 'good':
          c['good'] = (c['good'] ?? 0) + 1;
          break;
        case 'wasted':
        case 'underweight':
          c['under'] = (c['under'] ?? 0) + 1;
          break;
        case 'severelyWasted':
        case 'severe':
          c['severe'] = (c['severe'] ?? 0) + 1;
          break;
        case 'possibleOverweight':
          c['possibleOverweight'] = (c['possibleOverweight'] ?? 0) + 1;
          break;
        case 'overweight':
          c['overweight'] = (c['overweight'] ?? 0) + 1;
          break;
        case 'obese':
          c['obese'] = (c['obese'] ?? 0) + 1;
          break;
        default:
          c['other'] = (c['other'] ?? 0) + 1;
          break;
      }
    }
    return c;
  }

  @override
  Widget build(BuildContext context) {
    final bg = Colors.white;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Komposisi Status Gizi', style: AppTypography.headlineSmall),
          const SizedBox(height: 20),
          AspectRatio(
            aspectRatio: 1.3,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 50,
                centerSpaceColor: Colors.transparent,
                sectionsSpace: 2,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        _touchedIndex = -1;
                      } else {
                        _touchedIndex = response.touchedSection!.touchedSectionIndex;
                      }
                    });
                  },
                ),
                sections: _buildSections(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildLegend(),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${widget.entries.length} anak',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections() {
    final counts = _counts();
    final total = widget.entries.length;
    if (total == 0) {
      return [
        PieChartSectionData(
          value: 1,
          color: Colors.grey.shade200,
          title: '',
          radius: 65,
        ),
      ];
    }
    return List.generate(_keys.length, (i) {
      final count = counts[_keys[i]] ?? 0;
      final isTouched = _touchedIndex == i;
      return PieChartSectionData(
        value: count.toDouble(),
        color: _colors[i],
        title: count > 0 ? '${(count / total * 100).toStringAsFixed(1)}%' : '',
        radius: isTouched ? 75 : 65,
        titleStyle: TextStyle(
          fontSize: isTouched ? 13 : 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
        titlePositionPercentageOffset: 0.55,
      );
    });
  }

  Widget _buildLegend() {
    final counts = _counts();
    final total = widget.entries.length;
    return Center(
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: List.generate(_labels.length, (i) {
          final count = counts[_keys[i]] ?? 0;
          final pct = total == 0 ? 0.0 : (count / total * 100);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _colors[i].withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _colors[i].withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    color: _colors[i],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${_labels[i]}',
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _colors[i],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${pct.toStringAsFixed(1)}%',
                  style: AppTypography.labelSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _colors[i],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _PieDonutChartWrapper extends ConsumerWidget {
  final List<String> cities;

  const _PieDonutChartWrapper({required this.cities});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(adminChildrenProvider).entries;
    return _PieDonutChartWithData(cities: cities, entries: entries);
  }
}

class _BarStatusPerKota extends ConsumerStatefulWidget {
  final List<String> cities;

  const _BarStatusPerKota({required this.cities});

  @override
  ConsumerState<_BarStatusPerKota> createState() => _BarStatusPerKotaState();
}

class _BarStatusPerKotaState extends ConsumerState<_BarStatusPerKota> {
  String _selectedCity = 'Semua Kota';
  String _chartType = 'Grouped';

  static const _keys   = ['good', 'under', 'severe', 'possibleOverweight', 'overweight', 'obese', 'other'];
  static const _labels = ['Gizi Baik', 'Gizi Kurang', 'Gizi Buruk', 'Berisiko Gizi Lebih', 'Gizi Lebih', 'Obesitas', 'Belum Diukur'];
  static const _colors = [
    Color(0xFF639922),
    Color(0xFFBA7517),
    Color(0xFFE24B4A),
    Color(0xFFEA580C),
    Color(0xFFD85A30),
    Color(0xFF880E4F),
    Color(0xFF888780),
  ];

  @override
  Widget build(BuildContext context) {
    final bg = Colors.white;
    final entries = ref.watch(adminChildrenProvider).entries;
    final cityList = ['Semua Kota', ...widget.cities];
    final safeCity = cityList.contains(_selectedCity) ? _selectedCity : 'Semua Kota';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status Gizi per Kota', style: AppTypography.headlineSmall),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  value: safeCity,
                  items: cityList,
                  onChanged: (v) => setState(() => _selectedCity = v!),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDropdown(
                  value: _chartType,
                  items: const ['Grouped', 'Stacked'],
                  onChanged: (v) => setState(() => _chartType = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildLegendRow(),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 1.6,
            child: _buildBarChart(entries),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({required String value, required List<String> items, required ValueChanged<String?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: AppTypography.bodySmall,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: AppTypography.bodySmall))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLegendRow() {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: List.generate(_labels.length, (i) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 4),
            Text(_labels[i], style: AppTypography.labelSmall),
          ],
        );
      }),
    );
  }

  Widget _buildBarChart(List<AdminChildEntry> allEntries) {
    final filtered = _selectedCity == 'Semua Kota'
        ? allEntries
        : allEntries.where((e) => e.city == _selectedCity).toList();

    if (filtered.isEmpty) {
      return Center(child: Text('Belum ada data', style: AppTypography.bodyMedium.copyWith(color: Colors.grey)));
    }

    if (_chartType == 'Stacked') {
      return _buildStackedBarChart(filtered);
    }
    return _buildGroupedBarChart(filtered);
  }

  Widget _buildGroupedBarChart(List<AdminChildEntry> entries) {
    final counts = _counts(entries);
    final total = entries.length;

    final barGroups = List.generate(_keys.length, (i) {
      final val = counts[_keys[i]] ?? 0;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: val.toDouble(),
            color: _colors[i],
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (total == 0 ? 1 : total).toDouble() * 1.2,
        barGroups: barGroups,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == meta.max) return const SizedBox();
                return Text(
                  value.toInt().toString(),
                  style: AppTypography.labelSmall.copyWith(fontSize: 9),
                );
              },
            ),
          ),
          rightTitles: AxisTitles(axisNameWidget: const SizedBox()),
          topTitles: AxisTitles(axisNameWidget: const SizedBox()),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= _labels.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: RotatedBox(
                    quarterTurns: -1,
                    child: Text(
                      _labels[idx],
                      style: AppTypography.labelSmall.copyWith(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
              reservedSize: 60,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.shade200,
            strokeWidth: 1,
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${_labels[group.x]}\n${rod.toY.toString()} anak',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 11),
              );
            },
          ),
        ),
      ),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutQuart,
    );
  }

  Widget _buildStackedBarChart(List<AdminChildEntry> entries) {
    final counts = _counts(entries);
    final total = entries.length;
    final maxY = total == 0 ? 1.0 : total.toDouble();

    final barGroups = List.generate(_keys.length, (i) {
      double accumulated = 0;
      for (int j = 0; j < i; j++) {
        accumulated += (counts[_keys[j]] ?? 0).toDouble();
      }
      final val = counts[_keys[i]] ?? 0;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            fromY: accumulated,
            toY: accumulated + val.toDouble(),
            color: _colors[i],
            width: 24,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        barGroups: barGroups,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == meta.max) return const SizedBox();
                return Text(
                  value.toInt().toString(),
                  style: AppTypography.labelSmall.copyWith(fontSize: 9),
                );
              },
            ),
          ),
          rightTitles: AxisTitles(axisNameWidget: const SizedBox()),
          topTitles: AxisTitles(axisNameWidget: const SizedBox()),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= _labels.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: RotatedBox(
                    quarterTurns: -1,
                    child: Text(
                      _labels[idx],
                      style: AppTypography.labelSmall.copyWith(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
              reservedSize: 60,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.shade200,
            strokeWidth: 1,
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${_labels[group.x]}\n${rod.toY.toStringAsFixed(0)} anak',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 11),
              );
            },
          ),
        ),
      ),
    );
  }

  Map<String, int> _counts(List<AdminChildEntry> entries) {
    final c = <String, int>{
      'good': 0,
      'under': 0,
      'severe': 0,
      'possibleOverweight': 0,
      'overweight': 0,
      'obese': 0,
      'other': 0
    };
    for (final e in entries) {
      switch (e.weightForHeightStatus) {
        case 'normal':
        case 'good':
          c['good'] = (c['good'] ?? 0) + 1;
          break;
        case 'wasted':
        case 'underweight':
          c['under'] = (c['under'] ?? 0) + 1;
          break;
        case 'severelyWasted':
        case 'severe':
          c['severe'] = (c['severe'] ?? 0) + 1;
          break;
        case 'possibleOverweight':
          c['possibleOverweight'] = (c['possibleOverweight'] ?? 0) + 1;
          break;
        case 'overweight':
          c['overweight'] = (c['overweight'] ?? 0) + 1;
          break;
        case 'obese':
          c['obese'] = (c['obese'] ?? 0) + 1;
          break;
        default:
          c['other'] = (c['other'] ?? 0) + 1;
          break;
      }
    }
    return c;
  }
}

class _HorizontalBarComparison extends ConsumerStatefulWidget {
  final List<String> cities;

  const _HorizontalBarComparison({required this.cities});

  @override
  ConsumerState<_HorizontalBarComparison> createState() => _HorizontalBarComparisonState();
}

class _HorizontalBarComparisonState extends ConsumerState<_HorizontalBarComparison> {
  int _selectedStatusIdx = 0;

  static const _labels = ['Gizi Baik', 'Gizi Kurang', 'Gizi Buruk', 'Berisiko Gizi Lebih', 'Gizi Lebih', 'Obesitas', 'Belum Diukur'];
  static const _colors = [
    Color(0xFF16A34A), // Gizi Baik
    Color(0xFFD97706), // Gizi Kurang
    Color(0xFFDC2626), // Gizi Buruk
    Color(0xFFEA580C), // Berisiko Gizi Lebih
    Color(0xFFE11D48), // Gizi Lebih
    Color(0xFF880E4F), // Obesitas (roseDark)
    Color(0xFF475569), // Belum Diukur
  ];

  @override
  Widget build(BuildContext context) {
    final bg = Colors.white;
    final entries = ref.watch(adminChildrenProvider).entries;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Perbandingan Kota', style: AppTypography.headlineSmall),
          const SizedBox(height: 14),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _labels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final isActive = _selectedStatusIdx == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedStatusIdx = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? _colors[i] : _colors[i].withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _colors[i].withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      _labels[i],
                      style: AppTypography.labelSmall.copyWith(
                        color: isActive ? Colors.white : _colors[i],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 1.4,
            child: _buildHorizontalChart(entries),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalChart(List<AdminChildEntry> allEntries) {
    final cityMap = <String, int>{};
    for (final e in allEntries) {
      final city = e.city ?? 'Lainnya';
      switch (e.weightForHeightStatus) {
        case 'normal':
        case 'good':
          if (_selectedStatusIdx == 0) cityMap[city] = (cityMap[city] ?? 0) + 1;
          break;
        case 'wasted':
        case 'underweight':
          if (_selectedStatusIdx == 1) cityMap[city] = (cityMap[city] ?? 0) + 1;
          break;
        case 'severelyWasted':
        case 'severe':
          if (_selectedStatusIdx == 2) cityMap[city] = (cityMap[city] ?? 0) + 1;
          break;
        case 'possibleOverweight':
          if (_selectedStatusIdx == 3) cityMap[city] = (cityMap[city] ?? 0) + 1;
          break;
        case 'overweight':
          if (_selectedStatusIdx == 4) cityMap[city] = (cityMap[city] ?? 0) + 1;
          break;
        case 'obese':
          if (_selectedStatusIdx == 5) cityMap[city] = (cityMap[city] ?? 0) + 1;
          break;
        default:
          if (_selectedStatusIdx == 6) cityMap[city] = (cityMap[city] ?? 0) + 1;
          break;
      }
    }

    if (cityMap.isEmpty) {
      return Center(child: Text('Belum ada data', style: AppTypography.bodyMedium.copyWith(color: Colors.grey)));
    }

    final sorted = cityMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    final barGroups = List.generate(sorted.length, (i) {
      final entry = sorted[i];
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: entry.value.toDouble(),
            color: _colors[_selectedStatusIdx],
            width: 16,
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
          ),
        ],
      );
    });

    final maxVal = (sorted.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.2).clamp(1, double.infinity).toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxVal,
        barGroups: barGroups,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == meta.max) return const SizedBox();
                return Text(
                  value.toInt().toString(),
                  style: AppTypography.labelSmall.copyWith(fontSize: 9),
                );
              },
            ),
          ),
          rightTitles: AxisTitles(axisNameWidget: const SizedBox()),
          topTitles: AxisTitles(axisNameWidget: const SizedBox()),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= sorted.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: RotatedBox(
                    quarterTurns: -1,
                    child: Text(
                      sorted[idx].key,
                      style: AppTypography.labelSmall.copyWith(fontSize: 9),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
              reservedSize: 60,
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.shade200,
            strokeWidth: 1,
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${sorted[group.x].key}\n${rod.toY.toStringAsFixed(0)} anak',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 11),
              );
            },
          ),
        ),
      ),
      duration: const Duration(milliseconds: 350),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendDot({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  final AnimationController controller;

  const _SkeletonRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        children: [
          _ShimmerBox(
            controller: controller,
            width: 36,
            height: 36,
            shape: BoxShape.circle,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _ShimmerBox(
                        controller: controller,
                        width: double.infinity,
                        height: 16,
                        borderRadius: 4,
                      ),
                    ),
                    const SizedBox(width: 24),
                    _ShimmerBox(
                      controller: controller,
                      width: 14,
                      height: 16,
                      borderRadius: 4,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _ShimmerBox(
                        controller: controller,
                        width: double.infinity,
                        height: 14,
                        borderRadius: 4,
                      ),
                    ),
                    const SizedBox(width: 24),
                    _ShimmerBox(
                      controller: controller,
                      width: 80,
                      height: 14,
                      borderRadius: 4,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _ShimmerBox(
                      controller: controller,
                      width: 40,
                      height: 14,
                      borderRadius: 4,
                    ),
                    const SizedBox(width: 8),
                    _ShimmerBox(
                      controller: controller,
                      width: 65,
                      height: 20,
                      borderRadius: 6,
                    ),
                    const SizedBox(width: 6),
                    _ShimmerBox(
                      controller: controller,
                      width: 65,
                      height: 20,
                      borderRadius: 6,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: AppTypography.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final AnimationController controller;
  final double width;
  final double height;
  final double borderRadius;
  final BoxShape shape;

  const _ShimmerBox({
    required this.controller,
    required this.width,
    required this.height,
    this.borderRadius = 4,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: shape,
            borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + (2.0 * controller.value), 0),
              end: Alignment(1.0 + (2.0 * controller.value), 0),
              colors: [
                AppColors.skeleton.withValues(alpha: 0.5),
                AppColors.skeleton,
                AppColors.skeleton.withValues(alpha: 0.5),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

class _DropdownField extends StatelessWidget {
  const _DropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.skeleton,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
          items:
              items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _RegionFilterBottomSheet extends StatefulWidget {
  final String initialProvince;
  final String initialCity;
  final String initialKecamatan;
  final String initialKelurahan;
  final Function(String prov, String city, String kec, String kel) onApply;

  const _RegionFilterBottomSheet({
    required this.initialProvince,
    required this.initialCity,
    required this.initialKecamatan,
    required this.initialKelurahan,
    required this.onApply,
  });

  @override
  State<_RegionFilterBottomSheet> createState() => _RegionFilterBottomSheetState();
}

class _RegionFilterBottomSheetState extends State<_RegionFilterBottomSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerCtrl;
  String _selectedProvince = 'Semua Provinsi';
  String _selectedCity = 'Semua Kota';
  String _selectedKecamatan = 'Semua Kecamatan';
  String _selectedKelurahan = 'Semua Kelurahan/Desa';

  List<LocationItem> _provinces = [];
  List<LocationItem> _cities = [];
  List<LocationItem> _districts = [];
  List<LocationItem> _villages = [];

  bool _loadingProvinces = false;
  bool _loadingCities = false;
  bool _loadingDistricts = false;
  bool _loadingVillages = false;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _selectedProvince = widget.initialProvince;
    _selectedCity = widget.initialCity;
    _selectedKecamatan = widget.initialKecamatan;
    _selectedKelurahan = widget.initialKelurahan;
    if (_selectedProvince != 'Semua Provinsi') {
      _loadingCities = true;
    }
    if (_selectedCity != 'Semua Kota') {
      _loadingDistricts = true;
    }
    if (_selectedKecamatan != 'Semua Kecamatan') {
      _loadingVillages = true;
    }
    _loadProvinces();
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  Widget _buildDropdownSkeleton() {
    return _ShimmerBox(
      controller: _shimmerCtrl,
      width: double.infinity,
      height: 48,
      borderRadius: 12,
    );
  }

  Future<void> _loadProvinces() async {
    setState(() => _loadingProvinces = true);
    try {
      final list = await LocationService.instance.getProvinces();
      if (mounted) {
        setState(() {
          _provinces = list;
          _loadingProvinces = false;
        });
        if (_selectedProvince != 'Semua Provinsi') {
          final provItem = _provinces.firstWhere(
            (p) => p.name.toLowerCase() == _selectedProvince.toLowerCase(),
            orElse: () => LocationItem(id: '', name: ''),
          );
          if (provItem.id.isNotEmpty) {
            _loadCities(provItem.id);
          }
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProvinces = false);
    }
  }

  Future<void> _loadCities(String provinceId) async {
    setState(() => _loadingCities = true);
    try {
      final list = await LocationService.instance.getRegencies(provinceId);
      if (mounted) {
        setState(() {
          _cities = list;
          _loadingCities = false;
        });
        if (_selectedCity != 'Semua Kota') {
          final cityItem = _cities.firstWhere(
            (c) => c.name.toLowerCase() == _selectedCity.toLowerCase(),
            orElse: () => LocationItem(id: '', name: ''),
          );
          if (cityItem.id.isNotEmpty) {
            _loadDistricts(cityItem.id);
          }
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingCities = false);
    }
  }

  Future<void> _loadDistricts(String cityId) async {
    setState(() => _loadingDistricts = true);
    try {
      final list = await LocationService.instance.getDistricts(cityId);
      if (mounted) {
        setState(() {
          _districts = list;
          _loadingDistricts = false;
        });
        if (_selectedKecamatan != 'Semua Kecamatan') {
          final distItem = _districts.firstWhere(
            (d) => d.name.toLowerCase() == _selectedKecamatan.toLowerCase(),
            orElse: () => LocationItem(id: '', name: ''),
          );
          if (distItem.id.isNotEmpty) {
            _loadVillages(distItem.id);
          }
        }
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDistricts = false);
    }
  }

  Future<void> _loadVillages(String districtId) async {
    setState(() => _loadingVillages = true);
    try {
      final list = await LocationService.instance.getVillages(districtId);
      if (mounted) {
        setState(() {
          _villages = list;
          _loadingVillages = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingVillages = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final provExists = _provinces.any((p) => p.name.toLowerCase() == _selectedProvince.toLowerCase());
    final safeProvince = provExists ? _selectedProvince : 'Semua Provinsi';

    final cityExists = _cities.any((c) => c.name.toLowerCase() == _selectedCity.toLowerCase());
    final safeCity = cityExists ? _selectedCity : 'Semua Kota';

    final kecExists = _districts.any((d) => d.name.toLowerCase() == _selectedKecamatan.toLowerCase());
    final safeKecamatan = kecExists ? _selectedKecamatan : 'Semua Kecamatan';

    final kelExists = _villages.any((v) => v.name.toLowerCase() == _selectedKelurahan.toLowerCase());
    final safeKelurahan = kelExists ? _selectedKelurahan : 'Semua Kelurahan/Desa';

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Wilayah',
                style: AppTypography.headlineLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          _buildDropdownLabel('Provinsi'),
          _loadingProvinces
              ? _buildDropdownSkeleton()
              : DropdownButtonFormField<String>(
                  initialValue: safeProvince,
                  isExpanded: true,
                  decoration: _dropdownDecoration(),
                  items: [
                    const DropdownMenuItem(value: 'Semua Provinsi', child: Text('Semua Provinsi')),
                    ..._provinces.map((p) => DropdownMenuItem(value: p.name, child: Text(p.name))),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    setState(() {
                      _selectedProvince = val;
                      _selectedCity = 'Semua Kota';
                      _selectedKecamatan = 'Semua Kecamatan';
                      _selectedKelurahan = 'Semua Kelurahan/Desa';
                      _cities = [];
                      _districts = [];
                      _villages = [];
                    });
                    if (val != 'Semua Provinsi') {
                      final item = _provinces.firstWhere((p) => p.name == val);
                      _loadCities(item.id);
                    }
                  },
                ),
          const SizedBox(height: 12),

          _buildDropdownLabel('Kabupaten / Kota'),
          _loadingCities
              ? _buildDropdownSkeleton()
              : DropdownButtonFormField<String>(
                  initialValue: safeCity,
                  isExpanded: true,
                  decoration: _dropdownDecoration(enabled: _selectedProvince != 'Semua Provinsi'),
                  items: [
                    const DropdownMenuItem(value: 'Semua Kota', child: Text('Semua Kota')),
                    ..._cities.map((c) => DropdownMenuItem(value: c.name, child: Text(c.name))),
                  ],
                  onChanged: _selectedProvince == 'Semua Provinsi'
                      ? null
                      : (val) {
                          if (val == null) return;
                          setState(() {
                            _selectedCity = val;
                            _selectedKecamatan = 'Semua Kecamatan';
                            _selectedKelurahan = 'Semua Kelurahan/Desa';
                            _districts = [];
                            _villages = [];
                          });
                          if (val != 'Semua Kota') {
                            final item = _cities.firstWhere((c) => c.name == val);
                            _loadDistricts(item.id);
                          }
                        },
                ),
          const SizedBox(height: 12),

          _buildDropdownLabel('Kecamatan'),
          _loadingDistricts
              ? _buildDropdownSkeleton()
              : DropdownButtonFormField<String>(
                  initialValue: safeKecamatan,
                  isExpanded: true,
                  decoration: _dropdownDecoration(enabled: _selectedCity != 'Semua Kota'),
                  items: [
                    const DropdownMenuItem(value: 'Semua Kecamatan', child: Text('Semua Kecamatan')),
                    ..._districts.map((d) => DropdownMenuItem(value: d.name, child: Text(d.name))),
                  ],
                  onChanged: _selectedCity == 'Semua Kota'
                      ? null
                      : (val) {
                          if (val == null) return;
                          setState(() {
                            _selectedKecamatan = val;
                            _selectedKelurahan = 'Semua Kelurahan/Desa';
                            _villages = [];
                          });
                          if (val != 'Semua Kecamatan') {
                            final item = _districts.firstWhere((d) => d.name == val);
                            _loadVillages(item.id);
                          }
                        },
                ),
          const SizedBox(height: 12),

          _buildDropdownLabel('Kelurahan / Desa'),
          _loadingVillages
              ? _buildDropdownSkeleton()
              : DropdownButtonFormField<String>(
                  initialValue: safeKelurahan,
                  isExpanded: true,
                  decoration: _dropdownDecoration(enabled: _selectedKecamatan != 'Semua Kecamatan'),
                  items: [
                    const DropdownMenuItem(value: 'Semua Kelurahan/Desa', child: Text('Semua Kelurahan/Desa')),
                    ..._villages.map((v) => DropdownMenuItem(value: v.name, child: Text(v.name))),
                  ],
                  onChanged: _selectedKecamatan == 'Semua Kecamatan'
                      ? null
                      : (val) {
                          if (val == null) return;
                          setState(() {
                            _selectedKelurahan = val;
                          });
                        },
                ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () {
              widget.onApply(
                _selectedProvince,
                _selectedCity,
                _selectedKecamatan,
                _selectedKelurahan,
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Terapkan Filter', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildDropdownLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(
        label,
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration({bool enabled = true}) {
    return InputDecoration(
      filled: true,
      fillColor: enabled ? AppColors.surfaceAlt : Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}

