import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/admin_models.dart';
import '../providers/admin_provider.dart';
import '../widgets/charts/pie_donut_chart.dart';
import '../widgets/charts/bar_status_chart.dart';
import '../widgets/charts/horizontal_bar.dart';

class AdminDashboardStatsTab extends ConsumerWidget {
  const AdminDashboardStatsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(adminChildrenProvider).entries;
    final cities = _extractCities(entries);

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
          PieDonutChart(entries: entries),
          const SizedBox(height: 16),
          BarStatusChart(cities: cities, entries: entries),
          const SizedBox(height: 16),
          HorizontalBarChart(cities: cities, entries: entries),
        ],
      ),
    );
  }

  List<String> _extractCities(List<AdminChildEntry> entries) {
    final cities = entries.map((e) => e.city).whereType<String>().toSet().toList();
    cities.sort();
    return cities;
  }
}
