import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/mocks/mock_data.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';

class GrowthChartScreen extends StatefulWidget {
  const GrowthChartScreen({super.key});
  @override
  State<GrowthChartScreen> createState() => _GrowthChartScreenState();
}

class _GrowthChartScreenState extends State<GrowthChartScreen> {
  int _filterIdx = 0; // 0=3Bln, 1=6Bln, 2=Semua
  int _navIdx = 1;
  final _filters = ['3 Bln', '6 Bln', 'Semua'];

  @override
  Widget build(BuildContext context) {
    final records = MockData.growthRecords;

    return Scaffold(
      backgroundColor: AppColors.background,
      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1AF06292),
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
        ),
        title: Text(
          'Grafik Pertumbuhan',
          style: AppTypography.headlineMedium.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.filter_list_rounded,
              color: AppColors.primary,
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFCE4EC)),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Filter Chips ──────────────────────────────────────────────────
            _buildFilterChips(),
            const SizedBox(height: AppSpacing.xl),

            // ── Status Bento Grid ─────────────────────────────────────────────
            _buildStatusGrid(),
            const SizedBox(height: AppSpacing.xl),

            // ── BB/Umur Chart ─────────────────────────────────────────────────
            _buildChartCard(
              title: 'Grafik BB/Umur',
              records: records,
              isWeight: true,
              yLabels: ['12kg', '10kg', '8kg', '6kg', '4kg'],
              xLabels: ['0m', '3m', '6m', '9m', '12m'],
              dataColor: AppColors.secondary,
            ),
            const SizedBox(height: AppSpacing.xl),

            // ── TB/Umur Chart ─────────────────────────────────────────────────
            _buildChartCard(
              title: 'Grafik TB/Umur',
              records: records,
              isWeight: false,
              yLabels: ['90cm', '80cm', '70cm', '60cm', '50cm'],
              xLabels: ['0m', '3m', '6m', '9m', '12m'],
              dataColor: AppColors.secondary,
              footerNote:
                  'Tinggi badan si kecil meningkat 2cm dari bulan lalu.',
              footerHighlight: 'Bagus sekali!',
            ),
            const SizedBox(height: AppSpacing.huge),
          ],
        ),
      ),

      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.grafik),
    );
  }

  // ── Filter Chips ──────────────────────────────────────────────────────────────
  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(_filters.length, (i) {
          final active = i == _filterIdx;
          return Padding(
            padding: EdgeInsets.only(
              right: i < _filters.length - 1 ? AppSpacing.md : 0,
            ),
            child: GestureDetector(
              onTap: () => setState(() => _filterIdx = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: active ? AppColors.primaryContainer : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.border,
                  ),
                ),
                child: Text(
                  _filters[i],
                  style: AppTypography.labelLarge.copyWith(
                    color: active ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Status Bento Grid ─────────────────────────────────────────────────────────
  Widget _buildStatusGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatusCard(
                label: 'BB/Umur',
                zscore: 'Z: -0.5',
                status: 'Gizi Baik',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatusCard(
                label: 'TB/Umur',
                zscore: 'Z: -1.2',
                status: 'Normal',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _StatusCardWide(
          label: 'BB/TB',
          value: 'Proporsional',
          status: 'Gizi Baik',
        ),
      ],
    );
  }

  // ── Chart Card ────────────────────────────────────────────────────────────────
  Widget _buildChartCard({
    required String title,
    required List<dynamic> records,
    required bool isWeight,
    required List<String> yLabels,
    required List<String> xLabels,
    required Color dataColor,
    String? footerNote,
    String? footerHighlight,
  }) {
    final spots = records.isEmpty
        ? _mockSpots(isWeight)
        : records.asMap().entries.map<FlSpot>((e) {
            final val = isWeight
                ? (e.value.weightKg as double)
                : (e.value.heightCm as double);
            return FlSpot(e.key.toDouble(), val);
          }).toList();

    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) * 1.2;
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) * 0.85;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const Icon(
                Icons.info_outline_rounded,
                color: AppColors.textHint,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Chart
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: AppColors.divider,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    left: BorderSide(color: AppColors.divider, width: 1.5),
                    bottom: BorderSide(color: AppColors.divider, width: 1.5),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (v, _) => Text(
                        isWeight
                            ? '${v.toStringAsFixed(0)}kg'
                            : '${v.toStringAsFixed(0)}cm',
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.textHint,
                          fontSize: 9,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, _) {
                        final labels = ['0m', '3m', '6m', '9m', '12m'];
                        final idx = v.toInt();
                        if (idx < 0 || idx >= labels.length)
                          return const SizedBox.shrink();
                        return Text(
                          labels[idx],
                          style: AppTypography.labelSmall.copyWith(
                            color: AppColors.textHint,
                            fontSize: 9,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => AppColors.textPrimary,
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (spots) => spots.map((s) {
                      if (s.barIndex != 0) return null;
                      final unit = isWeight ? 'kg' : 'cm';
                      return LineTooltipItem(
                        '${s.y.toStringAsFixed(1)} $unit',
                        AppTypography.labelMedium.copyWith(color: Colors.white),
                      );
                    }).toList(),
                  ),
                ),
                lineBarsData: [
                  // Data anak
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: dataColor,
                    barWidth: 3.5,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (_, __, ___, i) => FlDotCirclePainter(
                        radius: i == spots.length - 1 ? 6 : 4,
                        color: dataColor,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          dataColor.withValues(alpha: 0.15),
                          dataColor.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  // +3SD
                  _refLine(
                    const Color(0xFFF48FB1),
                    isWeight ? 10.8 : 82.9,
                    isWeight ? 0.3 : 1.0,
                    [4, 4],
                  ),
                  // +2SD
                  _refLine(
                    AppColors.zScorePlus2,
                    isWeight ? 9.8 : 80.5,
                    isWeight ? 0.28 : 0.9,
                    [4, 4],
                  ),
                  // Median
                  _refLine(
                    AppColors.zScoreMedian,
                    isWeight ? 8.0 : 75.7,
                    isWeight ? 0.25 : 0.8,
                    [6, 3],
                  ),
                  // -2SD
                  _refLine(
                    AppColors.zScoreMinus2,
                    isWeight ? 6.3 : 68.6,
                    isWeight ? 0.22 : 0.7,
                    [4, 4],
                  ),
                  // -3SD
                  _refLine(
                    AppColors.zScoreMinus3,
                    isWeight ? 5.4 : 63.4,
                    isWeight ? 0.2 : 0.6,
                    [4, 4],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),
          const Divider(color: AppColors.divider),
          const SizedBox(height: AppSpacing.md),

          // Legend
          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.sm,
            children: [
              _legendItem(
                AppColors.zScoreMedian,
                'Median (Normal)',
                dashed: false,
              ),
              _legendItem(AppColors.zScoreMinus2, 'SD Reference', dashed: true),
              _legendItem(dataColor, 'Data Anak', dashed: false, thick: true),
            ],
          ),

          // Footer note
          if (footerNote != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.straighten_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          footerNote,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (footerHighlight != null)
                          Text(
                            footerHighlight,
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFF007152),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _legendItem(
    Color color,
    String label, {
    bool dashed = false,
    bool thick = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: thick ? 16 : 12,
          height: thick ? 6 : 4,
          child: dashed
              ? CustomPaint(painter: _DashPainter(color: color))
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  LineChartBarData _refLine(
    Color color,
    double start,
    double step,
    List<int> dash,
  ) => LineChartBarData(
    spots: List.generate(5, (i) => FlSpot(i.toDouble(), start + i * step)),
    isCurved: true,
    color: color,
    barWidth: 1.5,
    dotData: const FlDotData(show: false),
    dashArray: dash,
  );

  List<FlSpot> _mockSpots(bool isWeight) => isWeight
      ? [
          const FlSpot(0, 7.5),
          const FlSpot(1, 8.0),
          const FlSpot(2, 8.6),
          const FlSpot(3, 9.2),
          const FlSpot(4, 9.8),
        ]
      : [
          const FlSpot(0, 65.0),
          const FlSpot(1, 67.5),
          const FlSpot(2, 70.0),
          const FlSpot(3, 72.5),
          const FlSpot(4, 75.0),
        ];

  // ── Bottom Nav ────────────────────────────────────────────────────────────────
  Widget _buildBottomNav() {
    const items = [
      (Icons.home_rounded, Icons.home_outlined, 'Beranda'),
      (Icons.insights_rounded, Icons.insights_outlined, 'Grafik'),
      (Icons.history_rounded, Icons.history_outlined, 'Riwayat'),
      (Icons.person_rounded, Icons.person_outline_rounded, 'Profil'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        border: const Border(top: BorderSide(color: AppColors.border)),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF06292).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final active = i == _navIdx;
              final item = items[i];
              return GestureDetector(
                onTap: () {
                  setState(() => _navIdx = i);
                  if (i == 0) context.go(Routes.dashboard);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFFFFF0F5)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        active ? item.$1 : item.$2,
                        size: 24,
                        color: active
                            ? AppColors.primary
                            : const Color(0xFF9E9E9E),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 10,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: active
                              ? AppColors.primary
                              : const Color(0xFF9E9E9E),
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
    );
  }
}

// ── Status Card ───────────────────────────────────────────────────────────────
class _StatusCard extends StatelessWidget {
  final String label;
  final String zscore;
  final String status;

  const _StatusCard({
    required this.label,
    required this.zscore,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            zscore,
            style: AppTypography.headlineLarge.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF007152),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  status,
                  style: AppTypography.labelSmall.copyWith(
                    color: const Color(0xFF007152),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Status Card Wide ──────────────────────────────────────────────────────────
class _StatusCardWide extends StatelessWidget {
  final String label;
  final String value;
  final String status;

  const _StatusCardWide({
    required this.label,
    required this.value,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0DAD2B57),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.textHint,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                value,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.secondaryContainer,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF007152),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  status,
                  style: AppTypography.labelMedium.copyWith(
                    color: const Color(0xFF007152),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Dash Painter ──────────────────────────────────────────────────────────────
class _DashPainter extends CustomPainter {
  final Color color;
  const _DashPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 4).clamp(0, size.width), size.height / 2),
        paint,
      );
      x += 8;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
