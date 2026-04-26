import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/skeleton_loader.dart';

// ── Data ──────────────────────────────────────────────────────────────────────
// TODO: Hubungkan ke Firestore — collection /users/{uid}/children
const List<_ChildRow> _mockData = [];

const _puskesmasOptions = [
  'Semua Puskesmas',
  'Puskesmas Melati',
  'Puskesmas Mawar',
];
const _usiaOptions = ['Semua Usia', '0-12 Bulan', '13-24 Bulan', '25-60 Bulan'];

const _navItems = [
  (Icons.dashboard_rounded, 'Dashboard'),
  (Icons.child_care_rounded, 'Data Anak'),
  (Icons.insights_rounded, 'Statistik'),
  (Icons.assessment_rounded, 'Laporan'),
  (Icons.settings_rounded, 'Pengaturan'),
];

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  String _filterPuskesmas = 'Semua Puskesmas';
  String _filterUsia = 'Semua Usia';
  String _searchQuery = '';
  int _currentPage = 1;
  int _navIdx = 0;
  static const _perPage = 4;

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

  List<_ChildRow> get _filtered {
    var data = List<_ChildRow>.from(_mockData);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      data = data
          .where(
            (r) =>
                r.namaAnak.toLowerCase().contains(q) ||
                r.namaIbu.toLowerCase().contains(q),
          )
          .toList();
    }
    return data;
  }

  List<_ChildRow> get _paginated {
    final start = (_currentPage - 1) * _perPage;
    final end = (start + _perPage).clamp(0, _filtered.length);
    if (start >= _filtered.length) return [];
    return _filtered.sublist(start, end);
  }

  int get _totalPages => (_filtered.length / _perPage).ceil().clamp(1, 999);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        leading: Builder(
          builder: (ctx) => IconButton(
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
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Admin Growmon',
                      style: AppTypography.labelMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Puskesmas Melati',
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF3DDE1),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),

      // ── Drawer (Sidebar) ───────────────────────────────────────────────────
      drawer: _buildDrawer(),

      // ── Body ───────────────────────────────────────────────────────────────
      body: _isLoading
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: const [
                  SkeletonCard(height: 120),
                  SizedBox(height: 14),
                  SkeletonCard(height: 60),
                  SizedBox(height: 14),
                  SkeletonCard(height: 300),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome
                  Text(
                    'Ringkasan Pertumbuhan',
                    style: AppTypography.displayMedium.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Data terkini Puskesmas Melati per hari ini.',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Stat cards
                  _buildStatCards(),
                  const SizedBox(height: AppSpacing.xl),

                  // Search & filter
                  _buildSearchFilter(),
                  const SizedBox(height: AppSpacing.lg),

                  // Table
                  _buildTable(),
                  const SizedBox(height: AppSpacing.lg),

                  // Pagination
                  if (_totalPages > 1) _buildPagination(),
                  const SizedBox(height: AppSpacing.xxxl),

                  // Footer
                  _buildFooter(),
                ],
              ),
            ),

      // ── FAB ────────────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  // ── Drawer ────────────────────────────────────────────────────────────────────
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
                        color: active
                            ? const Color(0xFFFFF0F5)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: active
                            ? Border(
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
                            color: active
                                ? AppColors.primary
                                : const Color(0xFF64748B),
                            size: 22,
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Text(
                            item.$2,
                            style: AppTypography.labelLarge.copyWith(
                              color: active
                                  ? AppColors.primary
                                  : const Color(0xFF64748B),
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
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
          // Footer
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
                  'Super Admin Access',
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

  // ── Stat Cards ────────────────────────────────────────────────────────────────
  Widget _buildStatCards() {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _StatCard(
          icon: Icons.groups_rounded,
          value: '—',
          label: 'Total Anak Terdaftar',
          bgColor: const Color(0xFFEEF2FF),
          iconBg: const Color(0xFFE0E7FF),
          iconColor: const Color(0xFF4F46E5),
          valueColor: const Color(0xFF1E1B4B),
        ),
        _StatCard(
          icon: Icons.check_circle_rounded,
          value: '—',
          label: 'Gizi Baik',
          bgColor: const Color(0xFFECFDF5),
          iconBg: const Color(0xFFD1FAE5),
          iconColor: AppColors.success,
          valueColor: AppColors.success,
        ),
        _StatCard(
          icon: Icons.warning_rounded,
          value: '—',
          label: 'Gizi Kurang',
          bgColor: const Color(0xFFFFF1F2),
          iconBg: const Color(0xFFFFE4E6),
          iconColor: AppColors.warning,
          valueColor: AppColors.warning,
        ),
        _StatCard(
          icon: Icons.error_rounded,
          value: '—',
          label: 'Gizi Buruk',
          bgColor: const Color(0xFFFEF2F2),
          iconBg: const Color(0xFFFEE2E2),
          iconColor: AppColors.primaryDark,
          valueColor: AppColors.primaryDark,
        ),
      ],
    );
  }

  // ── Search & Filter ───────────────────────────────────────────────────────────
  Widget _buildSearchFilter() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          // Search
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() {
              _searchQuery = v;
              _currentPage = 1;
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
          Row(
            children: [
              Expanded(
                child: _DropdownField(
                  value: _filterPuskesmas,
                  items: _puskesmasOptions,
                  onChanged: (v) => setState(() {
                    _filterPuskesmas = v!;
                    _currentPage = 1;
                  }),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DropdownField(
                  value: _filterUsia,
                  items: _usiaOptions,
                  onChanged: (v) => setState(() {
                    _filterUsia = v!;
                    _currentPage = 1;
                  }),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(
                    'Terapkan',
                    style: AppTypography.labelMedium.copyWith(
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
    );
  }

  // ── Table ─────────────────────────────────────────────────────────────────────
  Widget _buildTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              color: const Color(0xFFFFF0F2),
              child: Row(
                children: [
                  _th('No', flex: 0, width: 32),
                  _th('Nama Anak', flex: 3),
                  _th('Nama Ibu', flex: 3),
                  _th('Usia', flex: 0, width: 44),
                  _th('Status Gizi', flex: 2),
                  _th('Perkembangan', flex: 2),
                  _th('Aksi', flex: 0, width: 40),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),

            // Rows
            if (_paginated.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'Tidak ada data ditemukan',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textHint,
                    ),
                  ),
                ),
              )
            else
              ...List.generate(_paginated.length, (i) {
                final row = _paginated[i];
                final isAlt = i.isOdd;
                return _buildTableRow(row, isAlt);
              }),

            // Footer
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Menampilkan ${_paginated.length} dari ${_filtered.length} data',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Row(
                    children: [
                      _pageBtn(
                        Icons.chevron_left_rounded,
                        _currentPage > 1,
                        () => setState(() => _currentPage--),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Center(
                          child: Text(
                            '$_currentPage',
                            style: AppTypography.labelMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _pageBtn(
                        Icons.chevron_right_rounded,
                        _currentPage < _totalPages,
                        () => setState(() => _currentPage++),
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

  Widget _th(String label, {int flex = 1, double? width}) {
    final text = Text(
      label.toUpperCase(),
      style: AppTypography.labelSmall.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    );
    if (width != null) return SizedBox(width: width, child: text);
    return Expanded(flex: flex, child: text);
  }

  Widget _buildTableRow(_ChildRow row, bool isAlt) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      color: isAlt ? const Color(0xFFFFF8FA) : Colors.white,
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '${row.no.toString().padLeft(2, '0')}',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.namaAnak,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'ID: ${row.id}',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              row.namaIbu,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '${row.usia} bln',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: _StatusBadge(
              label: row.statusGizi,
              color: row.statusGizi == 'Gizi Baik'
                  ? AppColors.success
                  : row.statusGizi == 'Gizi Kurang'
                  ? AppColors.warning
                  : AppColors.primaryDark,
              bgColor: row.statusGizi == 'Gizi Baik'
                  ? const Color(0xFFECFDF5)
                  : row.statusGizi == 'Gizi Kurang'
                  ? const Color(0xFFFFF1F2)
                  : const Color(0xFFFFE4E6),
            ),
          ),
          Expanded(
            flex: 2,
            child: _StatusBadge(
              label: row.perkembangan,
              color: row.perkembangan == 'Sesuai Usia'
                  ? AppColors.primary
                  : row.perkembangan == 'Intervensi'
                  ? AppColors.error
                  : AppColors.textSecondary,
              bgColor: row.perkembangan == 'Sesuai Usia'
                  ? const Color(0xFFFFF0F5)
                  : row.perkembangan == 'Intervensi'
                  ? const Color(0xFFFEE2E2)
                  : const Color(0xFFF3DDE1),
            ),
          ),
          SizedBox(
            width: 40,
            child: IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.visibility_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pageBtn(IconData icon, bool enabled, VoidCallback onTap) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.textSecondary : AppColors.divider,
        ),
      ),
    );
  }

  // ── Pagination ────────────────────────────────────────────────────────────────
  Widget _buildPagination() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_totalPages.clamp(0, 5), (i) {
        final active = i + 1 == _currentPage;
        return GestureDetector(
          onTap: () => setState(() => _currentPage = i + 1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: active ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Center(
              child: Text(
                '${i + 1}',
                style: AppTypography.labelMedium.copyWith(
                  color: active ? Colors.white : AppColors.textSecondary,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ── Footer ────────────────────────────────────────────────────────────────────
  Widget _buildFooter() {
    return Column(
      children: [
        const Divider(color: AppColors.divider),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Kemenkes RI',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xl),
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Poltekkes Medan',
                style: AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '© 2026 - Pengembangan Aplikasi Growmon Berbasis Penelitian Hibah',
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
        const SizedBox(height: AppSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD9E1),
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color bgColor;
  final Color iconBg;
  final Color iconColor;
  final Color valueColor;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            ],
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

// ── Dropdown Field ────────────────────────────────────────────────────────────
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
          value: value,
          isDense: true,
          icon: const Icon(
            Icons.expand_more_rounded,
            size: 16,
            color: AppColors.textHint,
          ),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          items: items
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

// ── Status Badge ──────────────────────────────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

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

// ── Data Model ────────────────────────────────────────────────────────────────
class _ChildRow {
  final int no, usia;
  final String namaAnak, namaIbu, id, statusGizi, perkembangan;

  const _ChildRow({
    required this.no,
    required this.namaAnak,
    required this.namaIbu,
    required this.usia,
    required this.id,
    required this.statusGizi,
    required this.perkembangan,
  });
}
