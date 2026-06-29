import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../domain/admin_models.dart';

/// Horizontal bar chart untuk membandingkan status gizi antar kota.
class HorizontalBarChart extends StatefulWidget {
  final List<String> cities;
  final List<AdminChildEntry> entries;

  const HorizontalBarChart({
    super.key,
    required this.cities,
    required this.entries,
  });

  @override
  State<HorizontalBarChart> createState() => HorizontalBarChartState();
}

class HorizontalBarChartState extends State<HorizontalBarChart> {
  int _selectedStatusIdx = 0;

  static const _labels = ['Gizi Baik', 'Gizi Kurang', 'Gizi Buruk', 'Berisiko Gizi Lebih', 'Gizi Lebih', 'Obesitas', 'Belum Diukur'];
  static const _colors = [
    Color(0xFF16A34A),
    Color(0xFFD97706),
    Color(0xFFDC2626),
    Color(0xFFEA580C),
    Color(0xFFE11D48),
    Color(0xFF880E4F),
    Color(0xFF475569),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
            child: _buildHorizontalChart(widget.entries),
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
