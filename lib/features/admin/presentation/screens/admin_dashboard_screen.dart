
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

const _statusOptions = [
  'Semua Status',
  'Gizi Baik',
  'Gizi Kurang',
  'Gizi Buruk',
  'Gizi Lebih',
  'Belum Diukur',
];

const _navItems = [
  (Icons.dashboard_rounded, 'Dashboard'),
  (Icons.insights_rounded, 'Statistik'),
  (Icons.assessment_rounded, 'Laporan'),
  (Icons.logout_rounded, 'Logout'),
];

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenV2State();
}

class _AdminDashboardScreenV2State extends ConsumerState<AdminDashboardScreen> {
  final _searchCtrl = TextEditingController();
  String _filterStatus = 'Semua Status';
  String _filterCity = 'Semua Kota';
  int _navIdx = 0;
  bool _exporting = false;
  int _currentPage = 0;
  static const _kPageSize = 10;

  // (icon, label, fieldKey, color)
  static const _statCardDefs = [
    (Icons.child_care_rounded,       'Total Anak',   'total',       Color(0xFF6366F1)),
    (Icons.check_circle_rounded,    'Gizi Baik',    'gizibaik',    Color(0xFF16A34A)),
    (Icons.warning_amber_rounded,    'Gizi Kurang',  'gizikurang',  Color(0xFFD97706)),
    (Icons.heart_broken_rounded,     'Gizi Buruk',   'giziburuk',   Color(0xFFDC2626)),
    (Icons.trending_up_rounded,      'Gizi Lebih',   'gizilebih',   Color(0xFFE11D48)),
    (Icons.help_outline_rounded,     'Belum Diukur', 'belumDiukur', Color(0xFF64748B)),
  ];

// Client-side filtering

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('🔵 [AdminDashboard] Initializing provider...');
      ref.read(adminChildrenProvider); // ensure provider is alive
      // Check if user data exists
      _checkUserData();
    });
  }

  void _checkUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        debugPrint('🔴 [AdminDashboard] No user logged in');
        if (mounted) context.go(Routes.welcome);
        return;
      }

      final doc =
          await FirebaseFirestore.instance
              .collection(FirestoreSchema.users)
              .doc(user.uid)
              .get();

      if (!doc.exists) {
        debugPrint('🔴 [AdminDashboard] User document deleted, logging out');
        await FirebaseAuth.instance.signOut();
        if (mounted) context.go(Routes.welcome);
        return;
      }

      final role = doc.data()?[FirestoreSchema.fRole] as String? ?? 'parent';
      if (role != 'admin') {
        debugPrint('🔴 [AdminDashboard] User is not admin, redirecting');
        if (mounted) context.go(Routes.dashboard);
      }
    } catch (e) {
      debugPrint('🔴 [AdminDashboard] Error checking user data: $e');
    }
  }


  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String? _statusToCode(String label) => switch (label) {
    'Gizi Baik' => 'good',
    'Gizi Kurang' => 'under',
    'Gizi Buruk' => 'severe',
    'Gizi Lebih' => 'over',
    'Belum Diukur' => null,
    _ => null,
  };

  List<AdminChildEntry> _applyClientFilters(List<AdminChildEntry> allEntries) {
    return allEntries.where((entry) {
      // Search filter
      final searchQuery = _searchCtrl.text.toLowerCase();
      if (searchQuery.isNotEmpty) {
        final matchName = entry.childName.toLowerCase().contains(searchQuery);
        final matchParent = entry.parentName.toLowerCase().contains(
          searchQuery,
        );
        if (!matchName && !matchParent) return false;
      }

      // Status filter
      if (_filterStatus != 'Semua Status') {
        final code = _statusToCode(_filterStatus);
        if (code == null) {
          if (entry.nutritionalStatus != null) return false;
        } else {
          if (entry.nutritionalStatus != code) return false;
        }
      }

      // City filter
      if (_filterCity != 'Semua Kota') {
        if (entry.city != _filterCity) return false;
      }

      return true;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _filterStatus = 'Semua Status';
      _filterCity = 'Semua Kota';
      _searchCtrl.clear();
      _currentPage = 0;
    });
  }

  Future<void> _exportPdf() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final entries = ref.read(adminChildrenProvider).entries;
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
      _showSnack('Gagal export PDF: $e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportExcel() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final entries = ref.read(adminChildrenProvider).entries;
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
      _showSnack('Gagal export Excel: $e');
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        leading: Builder(
          builder:
              (ctx) => IconButton(
                onPressed: () => Scaffold.of(ctx).openDrawer(),
                icon: const Icon(Icons.menu_rounded, color: AppColors.primary),
              ),
        ),
        title: Text(
          'Growmon Admin',
          style: AppTypography.headlineLarge.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      drawer: _buildDrawer(),
      body: IndexedStack(
        index: _navIdx,
        children: [
          _buildDashboardBody(adminState),
          _buildStatistikTab(),
          _buildLaporanTab(),
        ],
      ),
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

            // ── Error Banner ─────────────────────────────────────────────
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

  Widget _buildStatistikTab() {
    final entries = ref.watch(adminChildrenProvider).entries;

    // Count by city
    final cityMap = <String, int>{};
    for (final e in entries) {
      final city = e.city ?? 'Lainnya';
      cityMap[city] = (cityMap[city] ?? 0) + 1;
    }

    // Count by status
    int gb = 0, gk = 0, gbr = 0, gl = 0, bd = 0;
    for (final e in entries) {
      switch (e.nutritionalStatus) {
        case 'good': gb++;
        case 'under': gk++;
        case 'severe': gbr++;
        case 'over' || 'obese': gl++;
        default: bd++;
      }
    }

    final statusData = [
      ('Gizi Baik',    gb,  const Color(0xFF22C55E)),
      ('Gizi Kurang',  gk,  const Color(0xFFF59E0B)),
      ('Gizi Buruk',   gbr, const Color(0xFFAD2B57)),
      ('Gizi Lebih',   gl,  const Color(0xFFE11D48)),
      ('Belum Diukur', bd,  const Color(0xFF94A3B8)),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistik Growmon', style: AppTypography.displayMedium),
          const SizedBox(height: 4),
          Text('Total ${entries.length} anak terdaftar',
              style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 20),

          // ── Summary chips (horizontal scroll) ──────────────────
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: statusData.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (ctx, i) {
                final d = statusData[i];
                final pct = entries.isEmpty ? 0.0 : (d.$2 / entries.length * 100);
                return Container(
                  width: 110,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [d.$3, d.$3.withValues(alpha: 0.72)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: d.$3.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${d.$2}',
                          style: AppTypography.headlineLarge.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                      Text(d.$1,
                          style: AppTypography.labelSmall.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${pct.toStringAsFixed(1)}%',
                          style: AppTypography.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // ── Donut chart card ────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.donut_large_rounded, color: Color(0xFF7C3AED), size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Distribusi Status Gizi', style: AppTypography.headlineSmall)),
                ]),
                const SizedBox(height: 20),
                _buildDonutChart(statusData, entries.length),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Horizontal bar chart card ───────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFD1FAE5), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.bar_chart_rounded, color: Color(0xFF16A34A), size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Anak per Kota/Kabupaten', style: AppTypography.headlineSmall)),
                ]),
                const SizedBox(height: 20),
                if (cityMap.isEmpty)
                  const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Belum ada data kota')))
                else
                  _buildHorizontalBarChart(cityMap),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Donut Chart ─────────────────────────────────────────────
  Widget _buildDonutChart(List<(String, int, Color)> data, int total) {
    if (total == 0) return const Center(child: Text('Belum ada data'));
    return SizedBox(
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(180, 180),
            painter: _DonutPainter(data.map((e) => (e.$2 / total, e.$3)).toList()),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$total', style: AppTypography.headlineMedium.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              Text('anak', style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Horizontal Bar Chart ────────────────────────────────────
  Widget _buildHorizontalBarChart(Map<String, int> cityMap) {
    final sorted = cityMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(8).toList();
    final max = top.isEmpty ? 1 : top.first.value.toDouble();
    return Column(
      children: List.generate(top.length, (i) {
        final pct = top[i].value / max;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(
                  top[i].key,
                  style: AppTypography.labelSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: pct,
                      child: Container(
                        height: 24,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.7)]),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 28,
                child: Text(
                  '${top[i].value}',
                  style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        );
      }),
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
                _buildSummaryRow('Gizi Lebih', '${stats.gizilebih}', const Color(0xFFE11D48)),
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

  Widget _buildPengaturanTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pengaturan', style: AppTypography.displayMedium),
          const SizedBox(height: 4),
          Text('Kelola aplikasi Growmon Admin.', style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('Info Aplikasi', style: AppTypography.headlineSmall),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSettingRow('Versi Aplikasi', '1.0.0'),
                _buildSettingRow('Platform', 'Flutter Android'),
                _buildSettingRow('Database', 'Firebase Firestore'),
                const Divider(height: 24),
                _buildSettingRow('Total Anak', '${ref.watch(adminChildrenProvider).entries.length}'),
                _buildSettingRow('Developer', 'Growmon Team'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.download_rounded, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('Export Data', style: AppTypography.headlineSmall),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _exporting ? null : _exportPdf,
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('Export PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _exporting ? null : _exportExcel,
                    icon: const Icon(Icons.table_chart_rounded),
                    label: const Text('Export Excel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildSettingRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Text(
                'Growmon Admin',
                style: AppTypography.headlineLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _navItems.length,
                itemBuilder: (ctx, i) {
                  final isLogout = i == _navItems.length - 1;
                  final active = !isLogout && i == _navIdx;
                  final item = _navItems[i];
                return Padding(
                  padding: EdgeInsets.only(
                    left: 12,
                    right: 12,
                    bottom: isLogout ? 8 : 2,
                    top: isLogout ? 16 : 2,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () async {
                        Navigator.pop(context);
                        if (isLogout) {
                          final dialogCtx = context;
                          final confirm = await showDialog<bool>(
                            context: dialogCtx,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Konfirmasi Logout'),
                              content: const Text('Yakin ingin keluar dari akun admin?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Batal'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Logout'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true && mounted) {
                            await FirebaseAuth.instance.signOut();
                            if (mounted) context.go(Routes.welcome);
                          }
                          return;
                        }
                        setState(() => _navIdx = i);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                        decoration: BoxDecoration(
                          color: active ? const Color(0xFFFFF0F5) : isLogout ? const Color(0xFFFFF1F2) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: isLogout ? Border.all(color: const Color(0xFFFFB3C1)) : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.$1,
                              color: isLogout ? AppColors.error : (active ? AppColors.primary : const Color(0xFF64748B)),
                              size: 22,
                            ),
                            const SizedBox(width: 14),
                            Text(
                              item.$2,
                              style: AppTypography.labelLarge.copyWith(
                                color: isLogout ? AppColors.error : (active ? AppColors.primary : const Color(0xFF64748B)),
                                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ));
  }

  // ── Stat Cards with Skeleton (lazy rendered in pairs) ──
  Widget _buildStatCards(AdminStats stats, bool isLoading) {
    if (isLoading && stats.total == 0) {
      return _buildStatCardsSkeleton();
    }

    int statVal(AdminStats s, String field) => switch (field) {
      'total' => s.total,
      'gizibaik' => s.gizibaik,
      'gizikurang' => s.gizikurang,
      'giziburuk' => s.giziburuk,
      'gizilebih' => s.gizilebih,
      'belumDiukur' => s.belumDiukur,
      _ => 0,
    };

    return Column(
      children: List.generate((_statCardDefs.length / 2).ceil(), (rowIdx) {
        final i1 = rowIdx * 2;
        final i2 = i1 + 1;
        return Padding(
          padding: EdgeInsets.only(bottom: rowIdx < (_statCardDefs.length / 2).ceil() - 1 ? 12 : 0),
          child: Row(
            children: [
              Expanded(child: _StatCard(
                icon: _statCardDefs[i1].$1,
                value: '${statVal(stats, _statCardDefs[i1].$3)}',
                label: _statCardDefs[i1].$2,
                gradStart: _statCardDefs[i1].$4,
                gradEnd: _statCardDefs[i1].$4,
              )),
              if (i2 < _statCardDefs.length) ...[
                const SizedBox(width: 12),
                Expanded(child: _StatCard(
                  icon: _statCardDefs[i2].$1,
                  value: '${statVal(stats, _statCardDefs[i2].$3)}',
                  label: _statCardDefs[i2].$2,
                  gradStart: _statCardDefs[i2].$4,
                  gradEnd: _statCardDefs[i2].$4,
                )),
              ] else
                const Expanded(child: SizedBox()),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatCardsSkeleton() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _SkeletonCard()),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _SkeletonCard()),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: _SkeletonCard()),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _SkeletonCard()),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: _SkeletonCard()),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _SkeletonCard()),
          ],
        ),
      ],
    );
  }

  // ── Search & Filter ──
  Widget _buildSearchFilter() {
    final citiesAsync = ref.watch(adminCitiesProvider);
    final cityList = citiesAsync.when(
      data: (cities) => cities,
      loading: () => <String>[],
      error: (_, __) => <String>[],
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() {
              _currentPage = 0;
            }),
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
          const SizedBox(height: AppSpacing.md),

          // Row 1: Status + Kota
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
                  value: _filterCity,
                  items: ['Semua Kota', ...cityList],
                  onChanged: (v) {
                    setState(() {
                      _filterCity = v!;
                      _currentPage = 0;
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Table ──
  Widget _buildTable(
    AdminListState adminState,
    List<AdminChildEntry> entries, {
    required int totalFiltered,
    required int currentPage,
    required int totalPages,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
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

          if (adminState.isLoading && adminState.entries.isEmpty)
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

          // ── Pagination Footer ──────────────────────────────────────────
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
                // Info baris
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
                // Tombol navigasi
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
                      child: ElevatedButton.icon(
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
                        icon: adminState.isLoading
                            ? const SizedBox(
                                width: 16, height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.chevron_right_rounded, size: 20),
                        label: Text(
                          adminState.isLoading ? 'Memuat...' : 'Berikutnya',
                        ),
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
    return Column(children: List.generate(5, (i) => _SkeletonRow()));
  }

  Widget _buildRow(AdminChildEntry entry, int no, bool isAlt) {
    final avatarWidget = AvatarUtils.childAvatar(
      ageMonths: entry.ageMonths,
      width: 36,
      height: 36,
      placeholder: Text(
        entry.gender == 'L' ? '♂' : '♀',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
    return GestureDetector(
      onTap: () => context.go('/admin/child/${entry.childId}?parentUid=${entry.parentUid}'),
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
                        entry.gender == 'L' ? '♂' : '♀',
                        style: AppTypography.bodyMedium.copyWith(
                          color: entry.gender == 'L'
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
                        label: entry.nutritionLabel,
                        color: _nutritionColor(entry.nutritionalStatus),
                        bgColor: _nutritionBgColor(entry.nutritionalStatus),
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

  Color _nutritionColor(String? s) => switch (s) {
    'good' => AppColors.success,
    'under' => AppColors.warning,
    'severe' || 'obese' || 'over' => AppColors.primaryDark,
    _ => AppColors.textHint,
  };
  Color _nutritionBgColor(String? s) => switch (s) {
    'good' => const Color(0xFFECFDF5),
    'under' => const Color(0xFFFFFBEB),
    'severe' || 'obese' || 'over' => const Color(0xFFFFE4E6),
    _ => const Color(0xFFF3F4F6),
  };
  Color _kpspColor(String? c) => switch (c) {
    'S' => AppColors.success,
    'M' => AppColors.warning,
    'P' => AppColors.error,
    _ => AppColors.textHint,
  };
  Color _kpspBgColor(String? c) => switch (c) {
    'S' => const Color(0xFFECFDF5),
    'M' => const Color(0xFFFFFBEB),
    'P' => const Color(0xFFFEE2E2),
    _ => const Color(0xFFF3F4F6),
  };
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this._slices);
  final List<(double, Color)> _slices;

  @override
  void paint(Canvas canvas, Size size) {
    if (_slices.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const gap = 0.05;
    var startAngle = -3.14159 / 2;
    for (final slice in _slices) {
      if (slice.$1 <= 0) { startAngle += slice.$1 * 2 * 3.14159; continue; }
      final sweepAngle = (slice.$1 * 2 * 3.14159 - gap).clamp(0.01, 2 * 3.14159);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..color = slice.$2
        ..strokeWidth = radius * 0.30
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.70),
        startAngle + gap / 2,
        sweepAngle,
        false,
        paint,
      );
      startAngle += slice.$1 * 2 * 3.14159;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// ── Widgets ──

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.gradStart,
    required this.gradEnd,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color gradStart;
  final Color gradEnd;

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final isSmall = screenW < 400;

    return Container(
      padding: EdgeInsets.all(isSmall ? 14 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: gradStart.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: isSmall ? 26 : 32,
                        fontWeight: FontWeight.w800,
                        color: gradStart,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: isSmall ? 40 : 50,
                height: isSmall ? 40 : 50,
                decoration: BoxDecoration(
                  color: gradStart.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: gradStart, size: isSmall ? 20 : 24),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [gradStart.withValues(alpha: 0.7), gradEnd.withValues(alpha: 0.3)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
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
                      width: 50,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 70,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Container(
              width: 150,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 70,
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(4),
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
        color: AppColors.surfaceAlt,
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
