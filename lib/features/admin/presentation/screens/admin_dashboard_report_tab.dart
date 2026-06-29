import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart' as pp;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_provider.dart';

class AdminDashboardReportTab extends ConsumerStatefulWidget {
  final Function(bool exporting)? onExportStateChanged;

  const AdminDashboardReportTab({super.key, this.onExportStateChanged});

  @override
  ConsumerState<AdminDashboardReportTab> createState() => _AdminDashboardReportTabState();
}

class _AdminDashboardReportTabState extends ConsumerState<AdminDashboardReportTab> {
  bool _exporting = false;

  List<AdminChildEntry> _applyClientFilters(List<AdminChildEntry> allEntries) {
    return allEntries;
  }

  Future<void> _exportPdf() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    widget.onExportStateChanged?.call(true);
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
      if (mounted) {
        setState(() => _exporting = false);
        widget.onExportStateChanged?.call(false);
      }
    }
  }

  Future<void> _exportExcel() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    widget.onExportStateChanged?.call(true);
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
      if (mounted) {
        setState(() => _exporting = false);
        widget.onExportStateChanged?.call(false);
      }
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
              child: _exporting
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                    )
                  : Icon(icon, color: AppColors.primary),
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
}
