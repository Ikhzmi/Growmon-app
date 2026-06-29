import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../domain/admin_models.dart';

class PieDonutChart extends StatefulWidget {
  final List<AdminChildEntry> entries;

  const PieDonutChart({super.key, required this.entries});

  @override
  State<PieDonutChart> createState() => _PieDonutChartState();
}

class _PieDonutChartState extends State<PieDonutChart> {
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

  int _touchedIndex = -1;

  Map<String, int> _counts() {
    final c = <String, int>{
      'good': 0, 'under': 0, 'severe': 0,
      'possibleOverweight': 0, 'overweight': 0, 'obese': 0, 'other': 0
    };
    for (final e in widget.entries) {
      switch (e.weightForHeightStatus) {
        case 'normal': case 'good': c['good'] = (c['good'] ?? 0) + 1; break;
        case 'wasted': case 'underweight': c['under'] = (c['under'] ?? 0) + 1; break;
        case 'severelyWasted': case 'severe': c['severe'] = (c['severe'] ?? 0) + 1; break;
        case 'possibleOverweight': c['possibleOverweight'] = (c['possibleOverweight'] ?? 0) + 1; break;
        case 'overweight': c['overweight'] = (c['overweight'] ?? 0) + 1; break;
        case 'obese': c['obese'] = (c['obese'] ?? 0) + 1; break;
        default: c['other'] = (c['other'] ?? 0) + 1; break;
      }
    }
    return c;
  }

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
          Text('Komposisi Status Gizi', style: AppTypography.headlineSmall),
          const SizedBox(height: 20),
          AspectRatio(
            aspectRatio: 1.3,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 50,
                centerSpaceColor: Colors.transparent,
                sectionsSpace: 2,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    setState(() {
                      if (!event.isInterestedForInteractions || response == null || response.touchedSection == null) {
                        _touchedIndex = -1;
                      } else {
                        _touchedIndex = response.touchedSection!.touchedSectionIndex;
                      }
                    });
                  },
                ),
                sections: _buildSections(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildLegend(),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${widget.entries.length} anak',
              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections() {
    final counts = _counts();
    final total = widget.entries.length;
    if (total == 0) {
      return [PieChartSectionData(value: 1, color: Colors.grey.shade200, title: '', radius: 65)];
    }
    return List.generate(_keys.length, (i) {
      final count = counts[_keys[i]] ?? 0;
      final isTouched = _touchedIndex == i;
      return PieChartSectionData(
        value: count.toDouble(),
        color: _colors[i],
        title: count > 0 ? '${(count / total * 100).toStringAsFixed(1)}%' : '',
        radius: isTouched ? 75 : 65,
        titleStyle: TextStyle(fontSize: isTouched ? 13 : 11, fontWeight: FontWeight.w700, color: Colors.white),
        titlePositionPercentageOffset: 0.55,
      );
    });
  }

  Widget _buildLegend() {
    final counts = _counts();
    final total = widget.entries.length;
    return Center(
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: List.generate(_labels.length, (i) {
          final count = counts[_keys[i]] ?? 0;
          final pct = total == 0 ? 0.0 : (count / total * 100);
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _colors[i].withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _colors[i].withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 6),
                Text(_labels[i], style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w600, color: _colors[i])),
                const SizedBox(width: 4),
                Text('${pct.toStringAsFixed(1)}%', style: AppTypography.labelSmall.copyWith(fontWeight: FontWeight.w700, color: _colors[i])),
              ],
            ),
          );
        }),
      ),
    );
  }
}