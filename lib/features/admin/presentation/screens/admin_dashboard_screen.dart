import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart' as pp;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import 'package:shimmer/shimmer.dart';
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
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final _searchCtrl = TextEditingController();
  String _filterStatus = 'Semua Status';
  String _filterCity = 'Semua Kota';
  int _navIdx = 0;
  bool _exporting = false;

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
    'Belum Diukur' => null, // special handling
    _ => null,
  };

  void _applyFilters() {
    final code =
        _filterStatus == 'Semua Status' ? null : _statusToCode(_filterStatus);
    ref.read(adminChildrenProvider.notifier).filterByStatus(code);
    if (_filterCity != 'Semua Kota') {
      ref.read(adminChildrenProvider.notifier).filterByCity(_filterCity);
    } else {
      ref.read(adminChildrenProvider.notifier).filterByCity(null);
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
      body: SingleChildScrollView(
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
            _buildStatCards(),
            const SizedBox(height: AppSpacing.xl),
            _buildSearchFilter(),
            const SizedBox(height: AppSpacing.lg),
            _buildTable(),
            const SizedBox(height: AppSpacing.xxxl),
            _buildFooter(),
          ],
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

  // ── Stat Cards (6 cards) ──
  Widget _buildStatCards() {
    final stats = ref.watch(adminStatsProvider);
    final isLoading = ref.watch(adminChildrenProvider).isLoading;

    if (isLoading && stats.total == 0) {
      return _buildStatSkeleton();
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

  // ── Search & Filter ──
  Widget _buildSearchFilter() {
    final citiesAsync = ref.watch(adminCitiesProvider);
    final cityList = citiesAsync.asData?.value ?? [];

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
                (v) => ref.read(adminChildrenProvider.notifier).search(v),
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
                    _applyFilters();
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
                    _applyFilters();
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
              onPressed: () {
                setState(() {
                  _filterStatus = 'Semua Status';
                  _filterCity = 'Semua Kota';
                  _searchCtrl.clear();
                });
                ref.read(adminChildrenProvider.notifier).refresh();
              },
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
  Widget _buildTable() {
    final adminState = ref.watch(adminChildrenProvider);
    final entries = adminState.entries;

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

          if (adminState.isLoading && entries.isEmpty)
            _buildTableSkeleton()
          else if (adminState.error != null && entries.isEmpty)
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
                      'Belum ada data anak',
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Data akan muncul setelah orang tua\nmenambahkan anak melalui aplikasi.',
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

          if (adminState.hasMore && entries.isNotEmpty)
            GestureDetector(
              onTap: () => ref.read(adminChildrenProvider.notifier).loadMore(),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Center(
                  child:
                      adminState.isLoading
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                          : Text(
                            'Muat lebih banyak...',
                            style: AppTypography.labelMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                ),
              ),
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
              'Menampilkan ${entries.length} data',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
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
          // Row 1: No + Name + Gender
          Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '${no}.',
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
          // Row 2: Parent + City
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
          // Row 3: Age + Status badges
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
    'appropriate' => AppColors.primary,
    'doubtful' => AppColors.warning,
    'deviation' => AppColors.error,
    _ => AppColors.textHint,
  };
  Color _kpspBgColor(String? c) => switch (c) {
    'appropriate' => const Color(0xFFFFF0F5),
    'doubtful' => const Color(0xFFFFFBEB),
    'deviation' => const Color(0xFFFEE2E2),
    _ => const Color(0xFFF3F4F6),
  };

  // ── Skeleton Loaders ──
  Widget _shimmerBox({double? width, double height = 16, double radius = 8}) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceAlt,
      highlightColor: Colors.white,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  Widget _buildStatSkeleton() {
    Widget card() => Expanded(
      child: Container(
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
            _shimmerBox(width: 40, height: 40, radius: AppRadius.md),
            const SizedBox(height: 12),
            _shimmerBox(width: 60, height: 24),
            const SizedBox(height: 6),
            _shimmerBox(width: 80, height: 12),
          ],
        ),
      ),
    );

    return Column(
      children: [
        Row(children: [card(), const SizedBox(width: AppSpacing.md), card()]),
        const SizedBox(height: AppSpacing.md),
        Row(children: [card(), const SizedBox(width: AppSpacing.md), card()]),
        const SizedBox(height: AppSpacing.md),
        Row(children: [card(), const SizedBox(width: AppSpacing.md), card()]),
      ],
    );
  }

  Widget _buildTableSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                _shimmerBox(width: 24, height: 24, radius: AppRadius.full),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shimmerBox(width: 120, height: 14),
                      const SizedBox(height: 6),
                      _shimmerBox(width: 180, height: 10),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          _shimmerBox(
                            width: 50,
                            height: 20,
                            radius: AppRadius.full,
                          ),
                          const SizedBox(width: 8),
                          _shimmerBox(
                            width: 60,
                            height: 20,
                            radius: AppRadius.full,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        const Divider(color: AppColors.divider),
        const SizedBox(height: AppSpacing.xl),
        Text(
          '© 2026 — Pengembangan Aplikasi Growmon Berbasis Penelitian Hibah',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Ketua: Sukaisi, S.SiT, M.Biomed',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          'Anggota: Zuraidah, S.SiT, M.Kes & Alfrianne, SST, MKM',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

// ── Stat Card ──
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color bgColor, iconBg, iconColor, valueColor;
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.bgColor,
    required this.iconBg,
    required this.iconColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: iconBg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTypography.displayMedium.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: iconColor.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Dropdown ──
class _DropdownField extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _DropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isDense: true,
          isExpanded: true,
          icon: const Icon(
            Icons.expand_more_rounded,
            size: 16,
            color: AppColors.textHint,
          ),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          items:
              items
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(
                        i,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ── Status Badge ──
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color, bgColor;
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
