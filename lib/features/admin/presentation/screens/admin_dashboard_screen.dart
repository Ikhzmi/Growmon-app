
import 'dart:io';
import 'dart:ui';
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



  bool get _hasActiveFilter =>
      _filterStatus != 'Semua Status' ||
      _filterCity != 'Semua Kota' ||
      _searchCtrl.text.isNotEmpty;

  void _resetFilters() {
    setState(() {
      _filterStatus = 'Semua Status';
      _filterCity = 'Semua Kota';
      _searchCtrl.clear();
      _currentPage = 0;
    });
  }

  /// Logout aman — tidak bergantung pada context drawer yang bisa stale
  Future<void> _handleLogout() async {
    final navigator = Navigator.of(context);

    final confirm = await showDialog<bool>(
      context: navigator.context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
            ),
            const SizedBox(width: 12),
            const Text('Konfirmasi Logout'),
          ],
        ),
        content: const Text('Yakin ingin keluar dari akun admin?'),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.border),
                  ),
                ),
                child: const Text('Batal'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Logout'),
              ),
            ],
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (confirm == true) {
      // Clear any pending callbacks first
      WidgetsBinding.instance.addPostFrameCallback((_) {});

      try {
        // SignOut on background - don't await
        FirebaseAuth.instance.signOut().then((_) {
          if (mounted) {
            context.go(Routes.welcome);
          }
        }).catchError((e) {
          debugPrint('🔴 [AdminDashboard] signOut error: $e');
          if (mounted) {
            context.go(Routes.welcome);
          }
        });
      } catch (e) {
        debugPrint('🔴 [AdminDashboard] Logout error: $e');
        if (mounted) {
          context.go(Routes.welcome);
        }
      }
    }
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
      backgroundColor: const Color(0xFFF8F0F4),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B1A4A), Color(0xFFD4246E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              'Growmon Admin',
              style: AppTypography.headlineLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.primary),
              ),
            ),
          // Logout button — top right
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Tooltip(
              message: 'Logout',
              child: Material(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: _handleLogout,
                  borderRadius: BorderRadius.circular(10),
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                  ),
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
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
      ('Gizi Buruk',   gbr, const Color(0xFFDC2626)),
      ('Gizi Lebih',   gl,  const Color(0xFFE11D48)),
      ('Belum Diukur', bd,  const Color(0xFF94A3B8)),
    ];

    // Count status by city
    final cityStatusMap = <String, Map<String, int>>{};
    for (final e in entries) {
      final city = e.city ?? 'Lainnya';
      cityStatusMap[city] ??= {'good': 0, 'under': 0, 'severe': 0, 'over': 0, 'other': 0};
      switch (e.nutritionalStatus) {
        case 'good': cityStatusMap[city]!['good'] = (cityStatusMap[city]!['good'] ?? 0) + 1;
        case 'under': cityStatusMap[city]!['under'] = (cityStatusMap[city]!['under'] ?? 0) + 1;
        case 'severe': cityStatusMap[city]!['severe'] = (cityStatusMap[city]!['severe'] ?? 0) + 1;
        case 'over' || 'obese': cityStatusMap[city]!['over'] = (cityStatusMap[city]!['over'] ?? 0) + 1;
        default: cityStatusMap[city]!['other'] = (cityStatusMap[city]!['other'] ?? 0) + 1;
      }
    }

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
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 600 + (i * 100)),
                  curve: Curves.elasticOut,
                  builder: (context, animValue, child) {
                    return Transform.scale(
                      scale: animValue,
                      child: Opacity(
                        opacity: animValue.clamp(0.0, 1.0),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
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
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // ── Donut chart card ────────────────────────────────────
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, animValue, child) {
              return Transform.scale(
                scale: 0.95 + (0.05 * animValue),
                child: Opacity(opacity: animValue, child: child),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 8)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFFA855F7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: const Color(0xFF7C3AED).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: const Icon(Icons.donut_large_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Distribusi Status Gizi', style: AppTypography.headlineSmall),
                          Text('Presentase berdasarkan data keseluruhan',
                              style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  _AnimatedDonutChart(data: statusData, total: entries.length),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Status Gizi per Kota/Kabupaten ──────────────────────
          _CityNutritionChart(cityStatusMap: cityStatusMap, statusColors: {
            'good': const Color(0xFF22C55E),
            'under': const Color(0xFFF59E0B),
            'severe': const Color(0xFFDC2626),
            'over': const Color(0xFFE11D48),
            'other': const Color(0xFF94A3B8),
          }),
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
                              fontFamily: 'Poppins',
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


  // ── Animated Stat Cards (2-column grid) ──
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
      _StatCardData(icon: Icons.trending_up_rounded, label: 'Gizi Lebih', value: stats.gizilebih, total: total, gradStart: const Color(0xFFE11D48), gradEnd: const Color(0xFFFB7185)),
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
    Widget skeletonCard() => Container(
      height: 90,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(16),
      ),
    );
    return Column(
      children: List.generate(3, (i) => Padding(
        padding: EdgeInsets.only(bottom: i < 2 ? 10 : 0),
        child: Row(
          children: [
            Expanded(child: skeletonCard()),
            const SizedBox(width: 10),
            Expanded(child: skeletonCard()),
          ],
        ),
      )),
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
          // Search + Reset row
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
              // Reset filter button — muncul animated saat ada filter aktif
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

          // Filter chips row: Status + Kota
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

          // Active filter indicator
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

// ── StatCard Data Model ────────────────────────────────────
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

// ── Animated Stat Card (compact, fills Expanded) ──────────
class _AnimatedStatCard extends StatelessWidget {
  final _StatCardData data;
  final int index;

  const _AnimatedStatCard({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    final pct = data.total == 0 ? 0.0 : (data.value / data.total).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
          children: [
            // Decorative circle — top right
            Positioned(
              top: -16,
              right: -12,
              child: Container(
                width: 56,
                height: 56,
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
                        fontSize: 9,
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
      ),
    );
  }
}



class _AnimatedDonutChart extends StatefulWidget {
  final List<(String, int, Color)> data;
  final int total;

  const _AnimatedDonutChart({required this.data, required this.total});

  @override
  State<_AnimatedDonutChart> createState() => _AnimatedDonutChartState();
}

class _AnimatedDonutChartState extends State<_AnimatedDonutChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.total == 0) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.pie_chart_outline_rounded, size: 48, color: AppColors.textHint),
              SizedBox(height: 8),
              Text('Belum ada data'),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return SizedBox(
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(200, 200),
                    painter: _AnimatedDonutPainter(
                      slices: widget.data.map((e) => (e.$2 / widget.total, e.$3)).toList(),
                      progress: _animation.value,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: widget.total),
                        duration: const Duration(milliseconds: 1000),
                        builder: (context, value, child) {
                          return Text(
                            '$value',
                            style: AppTypography.headlineMedium.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          );
                        },
                      ),
                      Text('anak', style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        // Legend
        Wrap(
          spacing: 16,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: widget.data.map((d) {
            return _LegendItem(color: d.$3, label: d.$1, value: d.$2);
          }).toList(),
        ),
      ],
    );
  }
}

class _LegendItem extends StatefulWidget {
  final Color color;
  final String label;
  final int value;

  const _LegendItem({required this.color, required this.label, required this.value});

  @override
  State<_LegendItem> createState() => _LegendItemState();
}

class _LegendItemState extends State<_LegendItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: widget.color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${widget.label}: ${widget.value}',
              style: AppTypography.labelSmall.copyWith(
                color: widget.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedDonutPainter extends CustomPainter {
  final List<(double, Color)> slices;
  final double progress;

  _AnimatedDonutPainter({required this.slices, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (slices.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const gap = 0.04;
    var startAngle = -3.14159 / 2;
    for (final slice in slices) {
      if (slice.$1 <= 0) { startAngle += slice.$1 * 2 * 3.14159; continue; }
      final sweepAngle = ((slice.$1 * 2 * 3.14159 - gap) * progress).clamp(0.01, 2 * 3.14159);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..color = slice.$2
        ..strokeWidth = radius * 0.28
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.72),
        startAngle + gap / 2,
        sweepAngle,
        false,
        paint,
      );
      startAngle += slice.$1 * 2 * 3.14159;
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedDonutPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ── City Nutrition Chart Widget ─────────────────────────────
class _CityNutritionChart extends StatefulWidget {
  final Map<String, Map<String, int>> cityStatusMap;
  final Map<String, Color> statusColors;

  const _CityNutritionChart({
    required this.cityStatusMap,
    required this.statusColors,
  });

  @override
  State<_CityNutritionChart> createState() => _CityNutritionChartState();
}

class _CityNutritionChartState extends State<_CityNutritionChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int? _selectedCityIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOutQuart);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cities = widget.cityStatusMap.keys.toList();
    if (cities.isEmpty) {
      return _buildEmptyChart();
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - animValue)),
          child: Opacity(opacity: animValue, child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, const Color(0xFFFAFBFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: const Color(0xFF3B82F6).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: const Icon(Icons.map_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status Gizi per Kota/Kabupaten', style: AppTypography.headlineSmall),
                    Text('Klik kota untuk melihat detail',
                        style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 24),
            // Legend
            _buildChartLegend(),
            const SizedBox(height: 20),
            // Interactive chart
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return _buildGroupedBarChart(cities, _animation.value);
              },
            ),
            // Detail card when city is selected
            if (_selectedCityIndex != null)
              _buildDetailCard(cities[_selectedCityIndex!]),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyChart() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.map_outlined, color: Color(0xFF6366F1), size: 32),
          ),
          const SizedBox(height: 16),
          Text('Belum ada data kota', style: AppTypography.bodyMedium),
          const SizedBox(height: 4),
          Text('Data akan muncul setelah anak memiliki informasi kota',
              style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildChartLegend() {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _buildLegendDot('Gizi Baik', widget.statusColors['good']!),
        _buildLegendDot('Gizi Kurang', widget.statusColors['under']!),
        _buildLegendDot('Gizi Buruk', widget.statusColors['severe']!),
        _buildLegendDot('Gizi Lebih', widget.statusColors['over']!),
        _buildLegendDot('Belum Diukur', widget.statusColors['other']!),
      ],
    );
  }

  Widget _buildLegendDot(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2))],
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }

  Widget _buildGroupedBarChart(List<String> cities, double animProgress) {
    if (cities.isEmpty) return const SizedBox();

    // Find max value for scaling
    int maxVal = 1;
    for (final city in cities) {
      final data = widget.cityStatusMap[city]!;
      final total = data.values.fold(0, (a, b) => a + b);
      if (total > maxVal) maxVal = total;
    }

    return SizedBox(
      height: 280,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(cities.length, (cityIdx) {
            final city = cities[cityIdx];
            final data = widget.cityStatusMap[city]!;
            final isSelected = _selectedCityIndex == cityIdx;

            return Padding(
              padding: EdgeInsets.only(right: cityIdx < cities.length - 1 ? 16 : 0),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCityIndex = _selectedCityIndex == cityIdx ? null : cityIdx;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFF0F4FF) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected ? Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.5), width: 2) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // City name
                      Text(
                        city,
                        style: AppTypography.labelSmall.copyWith(
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF6366F1) : AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      // Bar stack
                      SizedBox(
                        width: 48,
                        height: 180,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            // Background
                            Container(
                              width: 48,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceAlt,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            // Stacked bars with animation
                            _AnimatedBarStack(
                              data: data,
                              maxVal: maxVal,
                              colors: widget.statusColors,
                              progress: animProgress,
                              cityIndex: cityIdx,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Total count
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF6366F1) : AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${data.values.fold(0, (a, b) => a + b)}',
                          style: AppTypography.labelSmall.copyWith(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildDetailCard(String city) {
    final data = widget.cityStatusMap[city]!;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      builder: (context, animValue, child) {
        return Transform.scale(
          scale: 0.9 + (0.1 * animValue),
          child: Opacity(opacity: animValue, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF6366F1).withValues(alpha: 0.1), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on_rounded, color: Color(0xFF6366F1), size: 18),
                const SizedBox(width: 6),
                Text(city, style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _DetailItem(label: 'Gizi Baik', value: data['good']!, color: widget.statusColors['good']!),
                _DetailItem(label: 'Gizi Kurang', value: data['under']!, color: widget.statusColors['under']!),
                _DetailItem(label: 'Gizi Buruk', value: data['severe']!, color: widget.statusColors['severe']!),
                _DetailItem(label: 'Gizi Lebih', value: data['over']!, color: widget.statusColors['over']!),
                _DetailItem(label: 'Belum Diukur', value: data['other']!, color: widget.statusColors['other']!),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _DetailItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text('$value', style: AppTypography.labelLarge.copyWith(color: color, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: AppTypography.labelSmall.copyWith(fontSize: 9), textAlign: TextAlign.center, maxLines: 2),
          ],
        ),
      ),
    );
  }
}

class _AnimatedBarStack extends StatelessWidget {
  final Map<String, int> data;
  final int maxVal;
  final Map<String, Color> colors;
  final double progress;
  final int cityIndex;

  const _AnimatedBarStack({
    required this.data,
    required this.maxVal,
    required this.colors,
    required this.progress,
    required this.cityIndex,
  });

  @override
  Widget build(BuildContext context) {
    final keys = ['good', 'under', 'severe', 'over', 'other'];
    final segments = <(String, int, Color)>[];
    for (final key in keys) {
      segments.add((key, data[key] ?? 0, colors[key]!));
    }

    final total = data.values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox();

    return Stack(
      alignment: Alignment.bottomCenter,
      children: segments.where((s) => s.$2 > 0).map((segment) {
        final segmentHeight = (segment.$2 / maxVal) * 180 * progress;
        final isVisible = progress > (cityIndex * 0.1);
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: isVisible ? 1 : 0),
          duration: Duration(milliseconds: 800 + (cityIndex * 100)),
          curve: Curves.easeOutQuart,
          builder: (context, animValue, child) {
            return Opacity(
              opacity: animValue.clamp(0.0, 1.0),
              child: child,
            );
          },
          child: Container(
            width: 48,
            height: segmentHeight,
            decoration: BoxDecoration(
              color: segment.$3,
              borderRadius: BorderRadius.vertical(
                top: segment == segments.last
                    ? const Radius.circular(8)
                    : Radius.zero,
                bottom: segment == segments.first
                    ? const Radius.circular(8)
                    : Radius.zero,
              ),
              boxShadow: [
                BoxShadow(
                  color: segment.$3.withValues(alpha: 0.4),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        );
      }).toList(),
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
