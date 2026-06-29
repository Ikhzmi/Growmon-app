import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../shared/widgets/app_footer.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_provider.dart';
import '../widgets/admin_dropdown_field.dart';
import '../widgets/animated_stat_card.dart';
import '../widgets/models/stat_card_data.dart';
import '../widgets/shimmer_box.dart';
import '../widgets/skeleton_row.dart';
import '../widgets/status_badge.dart';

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

class AdminDashboardDataTab extends ConsumerStatefulWidget {
  final Function(bool exporting)? onExportStateChanged;

  const AdminDashboardDataTab({super.key, this.onExportStateChanged});

  @override
  ConsumerState<AdminDashboardDataTab> createState() => _AdminDashboardDataTabState();
}

class _AdminDashboardDataTabState extends ConsumerState<AdminDashboardDataTab>
    with TickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  String _filterStatus = 'Semua Status';
  String _filterCity = 'Semua Kota';
  String _sortBy = 'newest';
  String _filterProvince = 'Semua Provinsi';
  String _filterKecamatan = 'Semua Kecamatan';
  String _filterKelurahan = 'Semua Kelurahan/Desa';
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
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _shimmerCtrl.dispose();
    super.dispose();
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
        if (entry.district?.toLowerCase() != _filterKecamatan.toLowerCase()) return false;
      }

      if (_filterKelurahan != 'Semua Kelurahan/Desa') {
        if (entry.village?.toLowerCase() != _filterKelurahan.toLowerCase()) return false;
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

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminChildrenProvider);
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

  Widget _buildStatCards(AdminStats stats, bool isLoading) {
    if (isLoading && stats.total == 0) {
      return _buildStatCardsSkeleton();
    }

    final total = stats.total == 0 ? 1 : stats.total;
    final cardData = [
      StatCardData(icon: Icons.child_care_rounded, label: 'Total Anak', value: stats.total, total: stats.total, gradStart: const Color(0xFF6366F1), gradEnd: const Color(0xFF818CF8)),
      StatCardData(icon: Icons.check_circle_rounded, label: 'Gizi Baik', value: stats.gizibaik, total: total, gradStart: const Color(0xFF16A34A), gradEnd: const Color(0xFF4ADE80)),
      StatCardData(icon: Icons.warning_amber_rounded, label: 'Gizi Kurang', value: stats.gizikurang, total: total, gradStart: const Color(0xFFD97706), gradEnd: const Color(0xFFFBBF24)),
      StatCardData(icon: Icons.heart_broken_rounded, label: 'Gizi Buruk', value: stats.giziburuk, total: total, gradStart: const Color(0xFFDC2626), gradEnd: const Color(0xFFF87171)),
      StatCardData(icon: Icons.trending_up_rounded, label: 'Berisiko Gizi Lebih', value: stats.berisikogizilebih, total: total, gradStart: const Color(0xFFEA580C), gradEnd: const Color(0xFFF97316)),
      StatCardData(icon: Icons.trending_up_rounded, label: 'Gizi Lebih', value: stats.gizilebih, total: total, gradStart: const Color(0xFFE11D48), gradEnd: const Color(0xFFFB7185)),
      StatCardData(icon: Icons.monitor_weight_rounded, label: 'Obesitas', value: stats.obesitas, total: total, gradStart: const Color(0xFF880E4F), gradEnd: const Color(0xFFC2185B)),
      StatCardData(icon: Icons.help_outline_rounded, label: 'Belum Diukur', value: stats.belumDiukur, total: total, gradStart: const Color(0xFF475569), gradEnd: const Color(0xFF94A3B8)),
    ];

    Widget animCard(int i) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + i * 70),
      curve: Curves.easeOutCubic,
      builder: (_, anim, child) => Transform.translate(
        offset: Offset(0, 14 * (1 - anim)),
        child: Opacity(opacity: anim.clamp(0.0, 1.0), child: child),
      ),
      child: AnimatedStatCard(data: cardData[i], index: i),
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
                    ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 35,
                      height: 16,
                      borderRadius: 4,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 60,
                  height: 26,
                  borderRadius: 4,
                ),
                const SizedBox(height: 2),
                ShimmerBox(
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
                child: AdminDropdownField(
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
                child: AdminDropdownField(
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
    return Column(children: List.generate(5, (i) => SkeletonRow(controller: _shimmerCtrl)));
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
                      StatusBadge(
                        label: entry.bbtbLabel,
                        color: _bbtbColor(entry.weightForHeightStatus),
                        bgColor: _bbtbBgColor(entry.weightForHeightStatus),
                      ),
                      const SizedBox(width: 6),
                      StatusBadge(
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
    'obese' => AppColors.error,
    'overweight' => AppColors.error,
    'possibleOverweight' => AppColors.warning,
    'normal' || 'good' => AppColors.success,
    'wasted' || 'underweight' => AppColors.warning,
    'severelyWasted' || 'severe' => AppColors.error,
    _ => AppColors.textHint,
  };
  Color _bbtbBgColor(String? s) => switch (s) {
    'obese' => const Color(0xFFFFE4E6),
    'overweight' => const Color(0xFFFFE4E6),
    'possibleOverweight' => const Color(0xFFFFF3E0),
    'normal' || 'good' => const Color(0xFFECFDF5),
    'wasted' || 'underweight' => const Color(0xFFFFF3E0),
    'severelyWasted' || 'severe' => const Color(0xFFFFE4E6),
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

// Region Filter Bottom Sheet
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

  List<dynamic> _provinces = [];
  List<dynamic> _cities = [];
  List<dynamic> _districts = [];
  List<dynamic> _villages = [];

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
    return ShimmerBox(
      controller: _shimmerCtrl,
      width: double.infinity,
      height: 48,
      borderRadius: 12,
    );
  }

  Future<void> _loadProvinces() async {
    setState(() => _loadingProvinces = true);
    try {
      // TODO: Implement location loading
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _provinces = [];
          _loadingProvinces = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingProvinces = false);
    }
  }

  Future<void> _loadCities(String provinceId) async {
    setState(() => _loadingCities = true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _cities = [];
          _loadingCities = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingCities = false);
    }
  }

  Future<void> _loadDistricts(String cityId) async {
    setState(() => _loadingDistricts = true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _districts = [];
          _loadingDistricts = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDistricts = false);
    }
  }

  Future<void> _loadVillages(String districtId) async {
    setState(() => _loadingVillages = true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _villages = [];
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
}
