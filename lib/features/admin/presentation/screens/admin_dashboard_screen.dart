import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/mocks/mock_data.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  String _filterStatus = 'Semua';
  int _currentPage = 1;
  static const _perPage = 10;
  String _searchQuery = '';

  final _filterOptions = ['Semua', 'Gizi Baik', 'Gizi Kurang', 'Gizi Buruk'];

  // Data anak — kosong, akan diisi dari provider/backend
  final List<_ChildRow> _tableData = [];


  List<_ChildRow> get _filtered {
    var data = _tableData;
    if (_filterStatus != 'Semua') {
      data = data.where((r) => r.statusGizi == _filterStatus).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      data = data.where((r) => r.namaAnak.toLowerCase().contains(q) || r.namaIbu.toLowerCase().contains(q)).toList();
    }
    return data;
  }

  List<_ChildRow> get _paginatedData {
    final start = (_currentPage - 1) * _perPage;
    final end = (start + _perPage).clamp(0, _filtered.length);
    if (start >= _filtered.length) return [];
    return _filtered.sublist(start, end);
  }

  int get _totalPages => (_filtered.length / _perPage).ceil();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.sm), boxShadow: AppShadows.card),
              child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard Admin', style: AppTypography.headlineSmall),
            Text('Selamat datang, Admin', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: AppSpacing.lg),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text('ADMIN', style: AppTypography.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 1)),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          setState(() => _isLoading = true);
          await Future.delayed(const Duration(milliseconds: 800));
          if (mounted) setState(() => _isLoading = false);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stat cards
              _isLoading
                  ? Row(children: const [
                      Expanded(child: SkeletonCard(height: 80)),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(child: SkeletonCard(height: 80)),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(child: SkeletonCard(height: 80)),
                    ])
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _StatCard(value: MockData.totalChildren.toString(), label: 'Total Anak', color: AppColors.primary),
                          const SizedBox(width: AppSpacing.sm),
                          _StatCard(value: MockData.gizibaik.toString(), label: 'Gizi Baik', color: AppColors.success),
                          const SizedBox(width: AppSpacing.sm),
                          _StatCard(value: MockData.giziKurang.toString(), label: 'Gizi Kurang', color: AppColors.warning),
                          const SizedBox(width: AppSpacing.sm),
                          _StatCard(value: MockData.giziBuruk.toString(), label: 'Gizi Buruk', color: AppColors.error),
                        ],
                      ),
                    ),
              const SizedBox(height: AppSpacing.xl),

              // Search + filter + export
              AppTextField(
                label: 'Cari nama anak atau ibu...',
                controller: _searchCtrl,
                prefixIcon: Icons.search_rounded,
                onChanged: (v) => setState(() { _searchQuery = v; _currentPage = 1; }),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _filterOptions.map((f) {
                          final isSelected = _filterStatus == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.sm),
                            child: GestureDetector(
                              onTap: () => setState(() { _filterStatus = f; _currentPage = 1; }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primary : AppColors.surface,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                  border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                                ),
                                child: Text(f, style: AppTypography.labelSmall.copyWith(
                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                )),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  GestureDetector(
                    onTap: () {}, // TODO: export PDF
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs + 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.primary),
                      ),
                      child: Row(children: [
                        const Icon(Icons.picture_as_pdf_rounded, size: 16, color: AppColors.primaryDark),
                        const SizedBox(width: 4),
                        Text('PDF', style: AppTypography.labelSmall.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  GestureDetector(
                    onTap: () {}, // TODO: export Excel
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs + 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.secondary),
                      ),
                      child: Row(children: [
                        const Icon(Icons.table_chart_rounded, size: 16, color: AppColors.secondary),
                        const SizedBox(width: 4),
                        Text('Excel', style: AppTypography.labelSmall.copyWith(color: AppColors.secondary, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Table
              if (_isLoading) ...[
                const SkeletonCard(height: 300),
              ] else ...[
                _buildTable(),
                const SizedBox(height: AppSpacing.lg),
                _buildPagination(),
              ],
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTable() {
    final rows = _paginatedData;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(AppRadius.lg), topRight: Radius.circular(AppRadius.lg)),
            ),
            child: Row(
              children: const [
                SizedBox(width: 32, child: Text('No', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.primaryDark))),
                Expanded(flex: 3, child: Text('Nama Anak', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.primaryDark))),
                Expanded(flex: 3, child: Text('Nama Ibu', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.primaryDark))),
                SizedBox(width: 36, child: Text('Usia', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.primaryDark))),
                Expanded(flex: 3, child: Text('Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11, color: AppColors.primaryDark))),
              ],
            ),
          ),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.xxxl),
              child: Text('Tidak ada data ditemukan', style: TextStyle(color: AppColors.textHint)),
            )
          else
            ...rows.asMap().entries.map((e) {
              final isAlt = e.key.isOdd;
              final row = e.value;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                color: isAlt ? AppColors.surfaceAlt : AppColors.surface,
                child: Row(
                  children: [
                    SizedBox(width: 32, child: Text('${row.no}', style: AppTypography.bodySmall.copyWith(color: AppColors.textHint))),
                    Expanded(flex: 3, child: Text(row.namaAnak, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600))),
                    Expanded(flex: 3, child: Text(row.namaIbu, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                    SizedBox(width: 36, child: Text('${row.usia}bln', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))),
                    Expanded(
                      flex: 3,
                      child: StatusChip(
                        label: row.statusGizi,
                        status: row.statusGizi == 'Gizi Baik' ? ChipStatus.good : row.statusGizi == 'Gizi Kurang' ? ChipStatus.warning : ChipStatus.danger,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    if (_totalPages <= 1) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_currentPage > 1)
          _PageBtn(label: '<', onTap: () => setState(() => _currentPage--)),
        ...List.generate(_totalPages, (i) => _PageBtn(
          label: '${i + 1}',
          isActive: i + 1 == _currentPage,
          onTap: () => setState(() => _currentPage = i + 1),
        )),
        if (_currentPage < _totalPages)
          _PageBtn(label: '>', onTap: () => setState(() => _currentPage++)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    width: 90,
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      boxShadow: AppShadows.card,
      border: Border(left: BorderSide(color: color, width: 4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: AppTypography.displayMedium.copyWith(color: color, fontSize: 22)),
        Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textSecondary)),
      ],
    ),
  );
}

class _PageBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  const _PageBtn({required this.label, required this.onTap, this.isActive = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
      ),
      child: Center(child: Text(label, style: AppTypography.labelMedium.copyWith(
        color: isActive ? Colors.white : AppColors.textSecondary,
        fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
      ))),
    ),
  );
}

class _ChildRow {
  final int no;
  final String namaAnak;
  final String namaIbu;
  final String usia;
  final String statusGizi;
  final String perkembangan;
  final String updatedAt;
  const _ChildRow({required this.no, required this.namaAnak, required this.namaIbu, required this.usia, required this.statusGizi, required this.perkembangan, required this.updatedAt});
}
