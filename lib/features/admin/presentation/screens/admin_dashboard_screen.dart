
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
  (Icons.child_care_rounded, 'Data Anak'),
  (Icons.insights_rounded, 'Statistik'),
  (Icons.assessment_rounded, 'Laporan'),
  (Icons.settings_rounded, 'Pengaturan'),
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

  // Client-side filtering
  List<AdminChildEntry> _filteredEntries = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('🔵 [AdminDashboard] Initializing provider...');
      ref.read(adminChildrenProvider);
      // Trigger lazy load after initial data is loaded
      _scheduleLazyLoad();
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

  void _scheduleLazyLoad() {
    debugPrint('🔵 [AdminDashboard] Scheduling lazy load...');
    // Wait for initial data to load, then trigger lazy load
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        final state = ref.read(adminChildrenProvider);
        debugPrint(
          '🔵 [AdminDashboard] Checking if ready for lazy load - entries: ${state.entries.length}, loading: ${state.isLoading}',
        );
        if (state.entries.isNotEmpty && !state.isLoading) {
          debugPrint('🔵 [AdminDashboard] Triggering lazy load...');
          ref.read(adminChildrenProvider.notifier).lazyLoadHealthData();
        } else {
          // Retry if not ready
          debugPrint('⚠️ [AdminDashboard] Not ready yet, retrying...');
          _scheduleLazyLoad();
        }
      }
    });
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
    });
  }

  Future<void> _exportPdf() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final entries =
          _filteredEntries.isEmpty
              ? ref.read(adminChildrenProvider).entries
              : _filteredEntries;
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
      final entries =
          _filteredEntries.isEmpty
              ? ref.read(adminChildrenProvider).entries
              : _filteredEntries;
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
    final allEntries = adminState.entries;

    // Apply client-side filters
    _filteredEntries = _applyClientFilters(allEntries);

    // Compute stats from ALL entries (not filtered)
    final stats = ref.watch(adminStatsProvider);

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
            )
          else ...[
            IconButton(
              onPressed: _exportPdf,
              icon: const Icon(
                Icons.picture_as_pdf_rounded,
                color: AppColors.primary,
              ),
              tooltip: 'Export PDF',
            ),
            IconButton(
              onPressed: _exportExcel,
              icon: const Icon(
                Icons.table_chart_rounded,
                color: AppColors.primary,
              ),
              tooltip: 'Export Excel',
            ),
          ],
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      drawer: _buildDrawer(),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(adminChildrenProvider.notifier).refresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ringkasan Pertumbuhan',
                style: AppTypography.displayMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Data terkini seluruh anak per hari ini.',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildStatCards(stats, adminState.isLoading),
              const SizedBox(height: AppSpacing.xl),
              _buildSearchFilter(),
              const SizedBox(height: AppSpacing.lg),
              _buildTable(adminState, _filteredEntries),
              const AppFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Drawer ──
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            height: 80,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            alignment: Alignment.centerLeft,
            child: Text(
              'Growmon Admin',
              style: AppTypography.headlineLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: List.generate(_navItems.length, (i) {
                  final active = i == _navIdx;
                  final item = _navItems[i];
                  return GestureDetector(
                    onTap: () {
                      setState(() => _navIdx = i);
                      Navigator.pop(context);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color:
                            active
                                ? const Color(0xFFFFF0F5)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border:
                            active
                                ? const Border(
                                  right: BorderSide(
                                    color: AppColors.primary,
                                    width: 3,
                                  ),
                                )
                                : null,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            item.$1,
                            color:
                                active
                                    ? AppColors.primary
                                    : const Color(0xFF64748B),
                            size: 22,
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Text(
                            item.$2,
                            style: AppTypography.labelLarge.copyWith(
                              color:
                                  active
                                      ? AppColors.primary
                                      : const Color(0xFF64748B),
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F2),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin Panel',
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Sistem Pemantauan Gizi',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Stat Cards with Skeleton ──
  Widget _buildStatCards(AdminStats stats, bool isLoading) {
    if (isLoading && stats.total == 0) {
      return _buildStatCardsSkeleton();
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.groups_rounded,
                value: '${stats.total}',
                label: 'Total Anak',
                bgColor: const Color(0xFFEEF2FF),
                iconBg: const Color(0xFFE0E7FF),
                iconColor: const Color(0xFF4F46E5),
                valueColor: const Color(0xFF1E1B4B),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.check_circle_rounded,
                value: '${stats.gizibaik}',
                label: 'Gizi Baik',
                bgColor: const Color(0xFFECFDF5),
                iconBg: const Color(0xFFD1FAE5),
                iconColor: AppColors.success,
                valueColor: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.warning_rounded,
                value: '${stats.gizikurang}',
                label: 'Gizi Kurang',
                bgColor: const Color(0xFFFFFBEB),
                iconBg: const Color(0xFFFEF3C7),
                iconColor: AppColors.warning,
                valueColor: AppColors.warning,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.error_rounded,
                value: '${stats.giziburuk}',
                label: 'Gizi Buruk',
                bgColor: const Color(0xFFFEF2F2),
                iconBg: const Color(0xFFFEE2E2),
                iconColor: AppColors.primaryDark,
                valueColor: AppColors.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.trending_up_rounded,
                value: '${stats.gizilebih}',
                label: 'Gizi Lebih',
                bgColor: const Color(0xFFFFF1F2),
                iconBg: const Color(0xFFFFE4E6),
                iconColor: const Color(0xFFE11D48),
                valueColor: const Color(0xFFE11D48),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatCard(
                icon: Icons.help_outline_rounded,
                value: '${stats.belumDiukur}',
                label: 'Belum Diukur',
                bgColor: const Color(0xFFF3F4F6),
                iconBg: const Color(0xFFE5E7EB),
                iconColor: const Color(0xFF6B7280),
                valueColor: const Color(0xFF374151),
              ),
            ),
          ],
        ),
      ],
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
            onChanged:
                (v) =>
                    setState(() {}), // Trigger rebuild for client-side filter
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
          Row(
            children: [
              Expanded(
                child: _DropdownField(
                  value: _filterStatus,
                  items: _statusOptions,
                  onChanged: (v) {
                    setState(() => _filterStatus = v!);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DropdownField(
                  value: _filterCity,
                  items: ['Semua Kota', ...cityList],
                  onChanged: (v) {
                    setState(() => _filterCity = v!);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: _resetFilters,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
              child: Text(
                'Reset Filter',
                style: AppTypography.labelMedium.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Table ──
  Widget _buildTable(AdminListState adminState, List<AdminChildEntry> entries) {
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

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: AppSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(AppRadius.xl),
                bottomRight: Radius.circular(AppRadius.xl),
              ),
            ),
            child: Text(
              'Menampilkan ${entries.length} dari ${adminState.entries.length} data',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isAlt ? const Color(0xFFFFF8FA) : Colors.white,
        border: const Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '$no.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
              ),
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
                  color:
                      entry.gender == 'L'
                          ? const Color(0xFF3B82F6)
                          : AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Row(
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
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: Row(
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
          ),
        ],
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

// ── Widgets ──

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.bgColor,
    required this.iconBg,
    required this.iconColor,
    required this.valueColor,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color bgColor;
  final Color iconBg;
  final Color iconColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTypography.displaySmall.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textSecondary,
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
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 60,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 80,
            height: 14,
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
