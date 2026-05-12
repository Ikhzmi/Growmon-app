import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';

class MpasiGuideScreen extends StatelessWidget {
  const MpasiGuideScreen({super.key});

  static const _guides = [
    _MpasiCard(
      stage: '6 Bulan',
      title: 'Bubur Labu Kuning Ayam',
      duration: '20 menit',
      difficulty: 'Mudah',
      steps: [
        '100g labu kuning, kukus hingga lunak (~10 mnt)',
        '50g dada ayam, rebus & suwir halus',
        'Blender labu + ayam + 2 sdm ASI/sufor',
        'Saring hingga tekstur sangat halus',
        'Sajikan hangat, porsi 2–3 sdm makan',
      ],
      nutrition: '~85 kkal | Protein 6g | Vit A tinggi',
      color: Color(0xFFF57C00),
      bg: Color(0xFFFFF8E1),
      icon: Icons.soup_kitchen_rounded,
    ),
    _MpasiCard(
      stage: '9 Bulan',
      title: 'Tim Ikan Kakap Bayam',
      duration: '25 menit',
      difficulty: 'Mudah',
      steps: [
        '80g ikan kakap fillet, pastikan bebas duri',
        '3 lembar daun bayam, cuci bersih',
        '3 sdm nasi putih',
        'Kukus ikan + bayam 8 menit hingga matang',
        'Tumbuk kasar, campur nasi, sajikan hangat',
      ],
      nutrition: '~120 kkal | Protein 10g | Zat Besi tinggi',
      color: Color(0xFF00897B),
      bg: Color(0xFFE0F2F1),
      icon: Icons.set_meal_rounded,
    ),
    _MpasiCard(
      stage: '12 Bulan',
      title: 'Nasi Tim Hati Ayam Wortel',
      duration: '30 menit',
      difficulty: 'Sedang',
      steps: [
        '50g hati ayam, rebus & haluskan',
        '1 buah wortel sedang, parut halus',
        '4 sdm nasi setengah matang',
        'Tumis bawang putih, masukkan hati + wortel',
        'Tambahkan nasi + 200ml kaldu, tim 10 mnt',
      ],
      nutrition: '~150 kkal | Zat Besi 7mg | Vit A sangat tinggi',
      color: Color(0xFFE91E8C),
      bg: Color(0xFFFCE4EC),
      icon: Icons.ramen_dining_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Panduan Resep MPASI',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _guides.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (ctx, i) => _MpasiCardWidget(card: _guides[i]),
      ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.mpasi),
    );
  }
}

class _MpasiCard {
  final String stage, title, duration, difficulty, nutrition;
  final List<String> steps;
  final Color color, bg;
  final IconData icon;
  const _MpasiCard({
    required this.stage,
    required this.title,
    required this.duration,
    required this.difficulty,
    required this.steps,
    required this.nutrition,
    required this.color,
    required this.bg,
    required this.icon,
  });
}

class _MpasiCardWidget extends StatefulWidget {
  final _MpasiCard card;
  const _MpasiCardWidget({required this.card});

  @override
  State<_MpasiCardWidget> createState() => _MpasiCardWidgetState();
}

class _MpasiCardWidgetState extends State<_MpasiCardWidget> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.card;
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: c.color.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: c.bg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(c.icon, color: c.color, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: c.bg,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                c.stage,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: c.color,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A0A12),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        color: c.color,
                        size: 28,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.timer_outlined,
                        label: c.duration,
                        color: c.color,
                      ),
                      const SizedBox(width: 12),
                      _InfoChip(
                        icon: Icons.bar_chart_rounded,
                        label: c.difficulty,
                        color: c.color,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.restaurant_rounded, size: 14, color: c.color),
                        const SizedBox(width: 6),
                        Text(
                          c.nutrition,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: c.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_expanded)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Divider(color: Color(0xFFF0E0E8)),
                    const SizedBox(height: 12),
                    Text(
                      'Langkah-langkah:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: c.color,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...c.steps.asMap().entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: c.bg,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${e.key + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: c.color,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              e.value,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF444444),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF888888)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF888888),
          ),
        ),
      ],
    );
  }
}