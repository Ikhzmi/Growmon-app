import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/mocks/mock_data.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/skeleton_loader.dart';
import '../../../../shared/widgets/status_chip.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isLoading = true;
  int _selectedIdx = 0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final children = MockData.children;
    final hasChild = children.isNotEmpty;
    final child = hasChild ? children[_selectedIdx] : null;
    final growth = MockData.growthRecords.isNotEmpty ? MockData.growthRecords.last : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 170,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.primary,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFF6B95), Color(0xFFAD2B57)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Halo, Ibu! 👋',
                                style: AppTypography.displaySmall.copyWith(color: Colors.white)),
                            const SizedBox(height: 4),
                            Text('Pantau si kecil hari ini',
                                style: AppTypography.bodyMedium.copyWith(color: Colors.white70)),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          width: 52, height: 52,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.25),
                            border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                          ),
                          child: const Icon(Icons.person_outline_rounded, color: Colors.white, size: 28),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Child selector
                  if (_isLoading)
                    const SkeletonCard(height: 44)
                  else if (hasChild) ...[
                    Text('Profil Anak',
                        style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: children.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (ctx, i) {
                          if (i == children.length) {
                            return GestureDetector(
                              onTap: () => context.push(Routes.childForm),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(AppRadius.full),
                                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                                ),
                                child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
                              ),
                            );
                          }
                          final c = children[i];
                          final sel = i == _selectedIdx;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedIdx = i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                              decoration: BoxDecoration(
                                gradient: sel ? AppColors.primaryGradientH : null,
                                color: sel ? null : AppColors.surface,
                                borderRadius: BorderRadius.circular(AppRadius.full),
                                border: Border.all(color: sel ? Colors.transparent : AppColors.border),
                                boxShadow: sel ? AppShadows.button : AppShadows.card,
                              ),
                              child: Text(c.name,
                                  style: AppTypography.labelMedium.copyWith(
                                      color: sel ? Colors.white : AppColors.textSecondary,
                                      fontWeight: FontWeight.w700)),
                            ),
                          );
                        },
                      ),
                    ),
                  ] else
                    GestureDetector(
                      onTap: () => context.push(Routes.parentForm),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradientH,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                          boxShadow: AppShadows.button,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 24),
                            const SizedBox(width: 12),
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Tambah Data Anak',
                                  style: AppTypography.headlineSmall.copyWith(color: Colors.white)),
                              Text('Mulai pantau tumbuh kembang si kecil',
                                  style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
                            ]),
                            const Spacer(),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white60, size: 16),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Summary card
                  if (_isLoading)
                    const SkeletonCard(height: 130)
                  else if (child != null) ...[
                    Text('Ringkasan', style: AppTypography.headlineSmall.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 10),
                    AppCard(
                      elevated: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient, shape: BoxShape.circle),
                              child: Center(
                                child: Text(child.name[0],
                                    style: AppTypography.headlineLarge.copyWith(color: Colors.white)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(child.name, style: AppTypography.headlineSmall),
                              Text('${child.ageMonths} bulan • ${child.gender == 'L' ? '♂' : '♀'}',
                                  style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                            ]),
                            const Spacer(),
                            const StatusChip(label: 'Aktif', status: ChipStatus.good),
                          ]),
                          const SizedBox(height: 14),
                          const Divider(color: AppColors.divider),
                          const SizedBox(height: 12),
                          if (growth != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _MetricItem(icon: Icons.monitor_weight_outlined, label: 'Berat',
                                    value: '${growth.weightKg}kg', color: AppColors.primary),
                                _MetricItem(icon: Icons.height_rounded, label: 'Tinggi',
                                    value: '${growth.heightCm}cm', color: AppColors.secondary),
                                _MetricItem(icon: Icons.circle_outlined, label: 'LK',
                                    value: '${growth.headCircumferenceCm ?? '—'}cm', color: const Color(0xFF7B1FA2)),
                              ],
                            )
                          else
                            Center(child: Text('Belum ada data pertumbuhan',
                                style: AppTypography.bodySmall.copyWith(color: AppColors.textHint))),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // 2x2 Grid menu
                  Text('Menu', style: AppTypography.headlineSmall.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.15,
                    children: [
                      _MenuCard(icon: Icons.straighten_rounded, label: 'Input Data',
                          subtitle: 'Ukur BB, TB, LK',
                          gradient: AppColors.primaryGradientH,
                          onTap: () => context.push(Routes.growthInput)),
                      _MenuCard(icon: Icons.bar_chart_rounded, label: 'Lihat Grafik',
                          subtitle: 'Kurva pertumbuhan',
                          gradient: const LinearGradient(colors: [Color(0xFF26A69A), Color(0xFF006B5F)]),
                          onTap: () => context.push(Routes.growthChart)),
                      _MenuCard(icon: Icons.quiz_outlined, label: 'Isi KPSP',
                          subtitle: 'Evaluasi perkembangan',
                          gradient: const LinearGradient(colors: [Color(0xFF9C27B0), Color(0xFF6A1B9A)]),
                          onTap: () => context.push(Routes.kpsp)),
                      _MenuCard(icon: Icons.lightbulb_outline_rounded, label: 'Rekomendasi',
                          subtitle: 'Tips gizi & stimulasi',
                          gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)]),
                          onTap: () => context.push(Routes.result)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.huge),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _MetricItem extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _MetricItem({required this.icon, required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Column(children: [
    Container(width: 44, height: 44,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.1)),
        child: Icon(icon, color: color, size: 22)),
    const SizedBox(height: 6),
    Text(value, style: AppTypography.headlineSmall.copyWith(color: color, fontWeight: FontWeight.w800)),
    Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
  ]);
}

class _MenuCard extends StatefulWidget {
  final IconData icon;
  final String label, subtitle;
  final Gradient gradient;
  final VoidCallback onTap;
  const _MenuCard({required this.icon, required this.label, required this.subtitle,
      required this.gradient, required this.onTap});
  @override
  State<_MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<_MenuCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 100),
        lowerBound: 0.94, upperBound: 1.0, value: 1.0);
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => _ctrl.reverse(),
    onTapUp: (_) { _ctrl.forward(); widget.onTap(); },
    onTapCancel: () => _ctrl.forward(),
    child: AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Transform.scale(scale: _ctrl.value, child: child),
      child: Container(
        decoration: BoxDecoration(
          gradient: widget.gradient,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.elevated,
        ),
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 48, height: 48,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(widget.icon, color: Colors.white, size: 26)),
          const Spacer(),
          Text(widget.label,
              style: AppTypography.headlineSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(widget.subtitle, style: AppTypography.labelSmall.copyWith(color: Colors.white70)),
        ]),
      ),
    ),
  );
}
