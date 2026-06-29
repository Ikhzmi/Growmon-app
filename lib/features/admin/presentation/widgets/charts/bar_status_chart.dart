import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../domain/admin_models.dart';

/// Bar chart untuk menampilkan status gizi per kota.
class BarStatusChart extends StatefulWidget {
  final List<String> cities;
  final List<AdminChildEntry> entries;

  const BarStatusChart({
    super.key,
    required this.cities,
    required this.entries,
  });

  @override
  State<BarStatusChart> createState() => BarStatusChartState();
}

class BarStatusChartState extends State<BarStatusChart> {
  String _selectedCity = 'Semua Kota';
  String _chartType = 'Grouped';

  static const _keys   = ['good', 'under', 'severe', 'possibleOverweight', 'overweight', 'obese', 'other'];
  static const _labels = ['Gizi Baik', 'Gizi Kurang', 'Gizi Buruk', 'Berisiko Gizi Lebih', 'Gizi Lebih', 'Obesitas', 'Belum Diukur'];
  static const _colors = [
    Color(0xFF639922),
    Color(0xFFBA7517),
    Color(0xFFE24B4A),
    Color(0xFFEA580C),
    Color(0xFFD85A30),
    Color(0xFF880E4F),
    Color(0xFF888780),
  ];

  @override
  Widget build(BuildContext context) {
    final cityList = ['Semua Kota', ...widget.cities];
    final safeCity = cityList.contains(_selectedCity) ? _selectedCity : 'Semua Kota';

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
          Text('Status Gizi per Kota', style: AppTypography.headlineSmall),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  value: safeCity,
                  items: cityList,
                  onChanged: (v) => setState(() => _selectedCity = v!),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDropdown(
                  value: _chartType,
                  items: const ['Grouped', 'Stacked'],
                  onChanged: (v) => setState(() => _chartType = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildLegendRow(),
          const SizedBox(height: 12),
          AspectRatio(
            aspectRatio: 1.6,
            child: _buildBarChart(widget.entries),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: AppTypography.bodySmall,
          items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, style: AppTypography.bodySmall))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildLegendRow() {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: List.generate(_labels.length, (i) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 4),
            Text(_labels[i], style: AppTypography.labelSmall),
          ],
        );
      }),
    );
  }

  Widget _buildBarChart(List<AdminChildEntry> allEntries) {
    final filtered = _selectedCity == 'Semua Kota'
        ? allEntries
        : allEntries.where((e) => e.city == _selectedCity).toList();

    if (filtered.isEmpty) {
      return Center(child: Text('Belum ada data', style: AppTypography.bodyMedium.copyWith(color: Colors.grey)));
    }

    if (_chartType == 'Stacked') {
      return _buildStackedBarChart(filtered);
    }
    return _buildGroupedBarChart(filtered);
  }

  Widget _buildGroupedBarChart(List<AdminChildEntry> entries) {
    final counts = _counts(entries);
    final total = entries.length;

    final barGroups = List.generate(_keys.length, (i) {
      final val = counts[_keys[i]] ?? 0;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: val.toDouble(),
            color: _colors[i],
            width: 20,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (total == 0 ? 1 : total).toDouble() * 1.2,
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
                if (idx < 0 || idx >= _labels.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: RotatedBox(
                    quarterTurns: -1,
                    child: Text(
                      _labels[idx],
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
                '${_labels[group.x]}\n${rod.toY.toString()} anak',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 11),
              );
            },
          ),
        ),
      ),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutQuart,
    );
  }

  Widget _buildStackedBarChart(List<AdminChildEntry> entries) {
    final counts = _counts(entries);
    final total = entries.length;
    final maxY = total == 0 ? 1.0 : total.toDouble();

    final barGroups = List.generate(_keys.length, (i) {
      double accumulated = 0;
      for (int j = 0; j < i; j++) {
        accumulated += (counts[_keys[j]] ??0).toDouble();
      }
      final val = counts[_keys[i]] ?? 0;
      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            fromY: accumulated,
            toY: accumulated + val.toDouble(),
            color: _colors[i],
            width: 24,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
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
                if (idx < 0 || idx >= _labels.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: RotatedBox(
                    quarterTurns: -1,
                    child: Text(
                      _labels[idx],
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
                '${_labels[group.x]}\n${rod.toY.toStringAsFixed(0)} anak',
                const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 11),
              );
            },
          ),
        ),
      ),
    );
  }

  Map<String, int> _counts(List<AdminChildEntry> entries) {
    final c = <String, int>{
      'good': 0,
      'under': 0,
      'severe': 0,
      'possibleOverweight': 0,
      'overweight': 0,
      'obese': 0,
      'other': 0
    };
    for (final e in entries) {
      switch (e.weightForHeightStatus) {
        case 'normal':
        case 'good':
          c['good'] = (c['good'] ?? 0) + 1;
          break;
        case 'wasted':
        case 'underweight':
          c['under'] = (c['under'] ?? 0) + 1;
          break;
        case 'severelyWasted':
        case 'severe':
          c['severe'] = (c['severe'] ?? 0) + 1;
          break;
        case 'possibleOverweight':
          c['possibleOverweight'] = (c['possibleOverweight'] ?? 0) + 1;
          break;
        case 'overweight':
          c['overweight'] = (c['overweight'] ?? 0) + 1;
          break;
        case 'obese':
          c['obese'] = (c['obese'] ?? 0) + 1;
          break;
        default:
          c['other'] = (c['other'] ?? 0) + 1;
          break;
      }
    }
    return c;
  }
}
