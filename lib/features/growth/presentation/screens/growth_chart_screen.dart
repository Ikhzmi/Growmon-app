import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/mocks/mock_data.dart';
import '../../../../shared/widgets/app_card.dart';

class GrowthChartScreen extends StatefulWidget {
  const GrowthChartScreen({super.key});
  @override
  State<GrowthChartScreen> createState() => _GrowthChartScreenState();
}

class _GrowthChartScreenState extends State<GrowthChartScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // WHO Z-Score reference data (simplified for demo)

  @override
  Widget build(BuildContext context) {
    final records = MockData.growthRecords;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface, borderRadius: BorderRadius.circular(12),
                boxShadow: AppShadows.card,
              ),
              child: const Icon(Icons.arrow_back_ios_rounded, size: 18, color: AppColors.textPrimary),
            ),
          ),
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Grafik Pertumbuhan', style: AppTypography.headlineMedium),
          Text('Kurva WHO', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(
                gradient: AppColors.primaryGradientH,
                borderRadius: BorderRadius.circular(AppRadius.full),
                boxShadow: AppShadows.button,
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w700),
              tabs: const [Tab(text: 'BB/U (Berat)'), Tab(text: 'TB/U (Tinggi)')],
            ),
          ),
        ),
      ),
      body: records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer, shape: BoxShape.circle),
                      child: const Icon(Icons.bar_chart_rounded,
                          size: 50, color: AppColors.primary),
                    ),
                    const SizedBox(height: 20),
                    Text('Belum Ada Data Grafik',
                        style: AppTypography.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text('Input data pertumbuhan anak terlebih dahulu',
                        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
                        textAlign: TextAlign.center),
                  ],
                ),
              ),
            )
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _ChartTab(
                  records: records,
                  isWeight: true,
                  touchedIndex: _tabCtrl.index == 0 ? _touchedIndex : -1,
                  onTouch: (i) => setState(() => _touchedIndex = i),
                ),
                _ChartTab(
                  records: records,
                  isWeight: false,
                  touchedIndex: _tabCtrl.index == 1 ? _touchedIndex : -1,
                  onTouch: (i) => setState(() => _touchedIndex = i),
                ),
              ],
            ),
    );
  }
}

// ── Chart Tab ─────────────────────────────────────────────────────────────────
class _ChartTab extends StatelessWidget {
  final List<dynamic> records;
  final bool isWeight;
  final int touchedIndex;
  final ValueChanged<int> onTouch;

  const _ChartTab({required this.records, required this.isWeight,
      required this.touchedIndex, required this.onTouch});

  Color get _dataColor => isWeight ? AppColors.primary : AppColors.secondary;
  String get _unit => isWeight ? 'kg' : 'cm';
  String get _title => isWeight ? 'Berat Badan/Usia' : 'Tinggi Badan/Usia';

  List<FlSpot> get _dataSpots => records.asMap().entries.map((e) {
    final val = isWeight
        ? (e.value.weightKg as double)
        : (e.value.heightCm as double);
    return FlSpot(e.key.toDouble(), val);
  }).toList();

  // Simplified WHO reference lines

  @override
  Widget build(BuildContext context) {
    final spots = _dataSpots;
    final maxY = (spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.2).ceilToDouble();
    final minY = (spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) * 0.85).floorToDouble();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status indicator
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradientH,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              boxShadow: AppShadows.elevated,
            ),
            child: Row(
              children: [
                const Icon(Icons.insights_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_title, style: AppTypography.headlineSmall.copyWith(color: Colors.white)),
                  Text('${records.length} titik data tercatat',
                      style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
                ]),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text('Normal ✓',
                      style: AppTypography.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Chart card
          AppCard(
            elevated: true,
            padding: const EdgeInsets.fromLTRB(12, 20, 20, 12),
            child: SizedBox(
              height: 260,
              child: LineChart(
                LineChartData(
                  minY: minY,
                  maxY: maxY,
                  clipData: const FlClipData.all(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: AppColors.divider, strokeWidth: 1, dashArray: [4, 4]),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0),
                            style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) => Text('${v.toInt() + 1}',
                            style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => AppColors.textPrimary,
                      tooltipRoundedRadius: 10,
                      getTooltipItems: (spots) => spots.map((s) {
                        if (s.barIndex != 0) return null;
                        return LineTooltipItem(
                          '${s.y.toStringAsFixed(1)} $_unit',
                          AppTypography.labelMedium.copyWith(color: Colors.white),
                        );
                      }).toList(),
                    ),
                  ),
                  lineBarsData: [
                    // Data line
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: _dataColor,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (_, __, ___, i) => FlDotCirclePainter(
                          radius: 5, color: _dataColor,
                          strokeWidth: 2, strokeColor: Colors.white),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [_dataColor.withOpacity(0.22), _dataColor.withOpacity(0.0)]),
                      ),
                    ),
                    // WHO -2SD
                    _refBarData(AppColors.zScoreMinus2, isWeight ? 6.3 : 63.0, isWeight ? 0.35 : 1.2, [4, 4]),
                    // WHO Median
                    _refBarData(AppColors.zScoreMedian, isWeight ? 8.0 : 68.0, isWeight ? 0.45 : 1.5, [6, 3]),
                    // WHO +2SD
                    _refBarData(AppColors.zScorePlus2, isWeight ? 9.8 : 73.0, isWeight ? 0.55 : 1.8, [4, 4]),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Legend
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Keterangan', style: AppTypography.headlineSmall),
                const SizedBox(height: 12),
                _LegendItem(color: _dataColor, label: 'Data Anak', dashed: false),
                _LegendItem(color: AppColors.zScoreMedian, label: 'Median (normal)', dashed: true),
                _LegendItem(color: AppColors.zScoreMinus2, label: '-2 SD (batas bawah)', dashed: true),
                _LegendItem(color: AppColors.zScorePlus2, label: '+2 SD (batas atas)', dashed: true),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.huge),
        ],
      ),
    );
  }

  LineChartBarData _refBarData(Color color, double start, double step, List<int> dash) =>
      LineChartBarData(
        spots: List.generate(records.length.clamp(2, 20),
            (i) => FlSpot(i.toDouble(), start + i * step)),
        isCurved: true,
        color: color,
        barWidth: 1.5,
        dotData: const FlDotData(show: false),
        dashArray: dash,
      );
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool dashed;
  const _LegendItem({required this.color, required this.label, required this.dashed});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Container(
        width: 28, height: 3,
        decoration: BoxDecoration(
          color: dashed ? Colors.transparent : color,
          borderRadius: BorderRadius.circular(2),
          border: dashed ? Border(bottom: BorderSide(color: color, width: 2)) : null,
        ),
        child: dashed
            ? CustomPaint(painter: _DashPainter(color: color))
            : null,
      ),
      const SizedBox(width: 10),
      Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
    ]),
  );
}

class _DashPainter extends CustomPainter {
  final Color color;
  const _DashPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color..strokeWidth = 2;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(x + 4, size.height / 2), paint);
      x += 8;
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
