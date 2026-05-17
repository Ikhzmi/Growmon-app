import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class AgeSpecificMpasiScreen extends StatelessWidget {
  final int ageMonths;
  const AgeSpecificMpasiScreen({super.key, required this.ageMonths});

  static const _allGuides = {
    '0–5 Bulan': <_MpasiCard>[],
    '6–8 Bulan': [
      _MpasiCard(
        stage: '6–8 Bulan',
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
        nutrition: '~85 kkal · Protein 6g · Vit A tinggi',
        color: Color(0xFFF57C00),
        bg: Color(0xFFFFF8E1),
        icon: Icons.soup_kitchen_rounded,
      ),
      _MpasiCard(
        stage: '6–8 Bulan',
        title: 'Puree Pisang Alpukat',
        duration: '10 menit',
        difficulty: 'Mudah',
        steps: [
          '½ buah pisang matang, haluskan',
          '¼ buah alpukat matang, keruk dagingnya',
          'Campur & blender halus',
          'Tambahkan 1 sdm ASI jika terlalu kental',
          'Sajikan segera, porsi 2–4 sdm',
        ],
        nutrition: '~110 kkal · Lemak baik · Kalium tinggi',
        color: Color(0xFF2E7D32),
        bg: Color(0xFFE8F5E9),
        icon: Icons.eco_rounded,
      ),
      _MpasiCard(
        stage: '6–8 Bulan',
        title: 'Bubur Beras Merah Tempe',
        duration: '25 menit',
        difficulty: 'Mudah',
        steps: [
          '3 sdm beras merah, masak menjadi bubur',
          '30g tempe, kukus & haluskan',
          'Campurkan tempe halus ke bubur panas',
          'Tambahkan 1 sdt minyak kelapa murni',
          'Saring atau blender, sajikan hangat',
        ],
        nutrition: '~95 kkal · Protein nabati · Serat tinggi',
        color: Color(0xFF795548),
        bg: Color(0xFFEFEBE9),
        icon: Icons.grain_rounded,
      ),
    ],
    '9–11 Bulan': [
      _MpasiCard(
        stage: '9–11 Bulan',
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
        nutrition: '~120 kkal · Protein 10g · Zat Besi tinggi',
        color: Color(0xFF00897B),
        bg: Color(0xFFE0F2F1),
        icon: Icons.set_meal_rounded,
      ),
      _MpasiCard(
        stage: '9–11 Bulan',
        title: 'Finger Food Kukis Oat Pisang',
        duration: '20 menit',
        difficulty: 'Mudah',
        steps: [
          '50g oatmeal, haluskan',
          '1 buah pisang matang, lumatkan',
          'Campur oatmeal + pisang hingga adonan rata',
          'Bentuk kecil-kecil, panggang 180°C 15 mnt',
          'Dinginkan sebelum diberikan ke bayi',
        ],
        nutrition: '~85 kkal · Karbohidrat kompleks · Kalium',
        color: Color(0xFFF57C00),
        bg: Color(0xFFFFF8E1),
        icon: Icons.cookie_outlined,
      ),
      _MpasiCard(
        stage: '9–11 Bulan',
        title: 'Nasi Tim Tahu Wortel',
        duration: '20 menit',
        difficulty: 'Mudah',
        steps: [
          '50g tahu putih, potong kecil-kecil',
          '1 buah wortel sedang, parut kasar',
          '4 sdm nasi setengah matang',
          'Tim semua bahan + 150ml kaldu ayam',
          'Tim hingga matang & bertekstur lembut',
        ],
        nutrition: '~105 kkal · Protein nabati · Beta-karoten',
        color: Color(0xFFE91E8C),
        bg: Color(0xFFFCE4EC),
        icon: Icons.restaurant_rounded,
      ),
    ],
    '12–23 Bulan': [
      _MpasiCard(
        stage: '12–23 Bulan',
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
        nutrition: '~150 kkal · Zat Besi 7mg · Vit A sangat tinggi',
        color: Color(0xFFE91E8C),
        bg: Color(0xFFFCE4EC),
        icon: Icons.ramen_dining_rounded,
      ),
      _MpasiCard(
        stage: '12–23 Bulan',
        title: 'Sup Ayam Sayuran Lembut',
        duration: '35 menit',
        difficulty: 'Sedang',
        steps: [
          '80g dada ayam, potong kecil-kecil',
          '1 buah wortel, potong dadu kecil',
          '2 kuntum brokoli, potong kecil',
          '3 sdm kentang potong kecil',
          'Rebus semua bahan + kaldu hingga lunak',
        ],
        nutrition: '~140 kkal · Protein 12g · Multi-vitamin',
        color: Color(0xFF1565C0),
        bg: Color(0xFFE3F2FD),
        icon: Icons.soup_kitchen_rounded,
      ),
      _MpasiCard(
        stage: '12–23 Bulan',
        title: 'Telur Dadar Sayuran',
        duration: '15 menit',
        difficulty: 'Mudah',
        steps: [
          '2 butir telur, kocok rata',
          '2 sdm bayam cincang halus',
          '2 sdm wortel parut halus',
          'Campur sayuran dengan kocokan telur',
          'Goreng tipis dengan sedikit minyak kelapa',
        ],
        nutrition: '~130 kkal · Protein lengkap · Zat Besi',
        color: Color(0xFF558B2F),
        bg: Color(0xFFF1F8E9),
        icon: Icons.egg_alt_rounded,
      ),
    ],
    '≥ 24 Bulan': [
      _MpasiCard(
        stage: '≥ 24 Bulan',
        title: 'Nasi + Ayam Kecap + Sayur',
        duration: '30 menit',
        difficulty: 'Sedang',
        steps: [
          '100g ayam, potong & marinasi kecap + bawang',
          'Goreng ayam hingga matang & kekuningan',
          'Tumis sayur (wortel, buncis, jagung)',
          '1 porsi nasi putih hangat',
          'Sajikan lengkap dengan sup/soto bening',
        ],
        nutrition: '~280 kkal · Protein 22g · Multi-mineral',
        color: Color(0xFF558B2F),
        bg: Color(0xFFF1F8E9),
        icon: Icons.dinner_dining_rounded,
      ),
      _MpasiCard(
        stage: '≥ 24 Bulan',
        title: 'Oatmeal Susu Buah Segar',
        duration: '10 menit',
        difficulty: 'Mudah',
        steps: [
          '5 sdm oatmeal instant',
          '200ml susu UHT full cream',
          'Masak hingga kental & creamy',
          'Tambahkan potongan stroberi/mangga/pisang',
          'Beri 1 sdt madu untuk anak >1 tahun',
        ],
        nutrition: '~250 kkal · Serat tinggi · Kalsium · Vit C',
        color: Color(0xFFE91E8C),
        bg: Color(0xFFFCE4EC),
        icon: Icons.breakfast_dining_rounded,
      ),
      _MpasiCard(
        stage: '≥ 24 Bulan',
        title: 'Soto Ayam Bening',
        duration: '45 menit',
        difficulty: 'Sedang',
        steps: [
          '150g ayam, rebus dengan bumbu',
          'Saring kaldu, suwir ayam halus',
          'Rebus bihun, tauge, & kol sebentar',
          'Tata bihun + ayam dalam mangkuk',
          'Siram kaldu panas, taburi bawang goreng',
        ],
        nutrition: '~220 kkal · Protein 18g · Elektrolit alami',
        color: Color(0xFF1565C0),
        bg: Color(0xFFE3F2FD),
        icon: Icons.ramen_dining_rounded,
      ),
    ],
  };

  static String _getAgeKey(int months) {
    if (months < 6) return '0–5 Bulan';
    if (months < 9) return '6–8 Bulan';
    if (months < 12) return '9–11 Bulan';
    if (months < 24) return '12–23 Bulan';
    return '≥ 24 Bulan';
  }

  static Color _getAgeColor(int months) {
    if (months < 6) return const Color(0xFF00897B);
    if (months < 9) return const Color(0xFFF57C00);
    if (months < 12) return const Color(0xFF00897B);
    if (months < 24) return const Color(0xFFE91E8C);
    return const Color(0xFF558B2F);
  }

  @override
  Widget build(BuildContext context) {
    final key = _getAgeKey(ageMonths);
    final guides = _allGuides[key] ?? [];
    final color = _getAgeColor(ageMonths);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Panduan Resep MPASI',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.child_care_rounded, size: 12, color: color),
                  const SizedBox(width: 5),
                  Text(
                    'Usia $key · ${guides.isEmpty ? "ASI Eksklusif" : "${guides.length} resep"}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (guides.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.water_drop_rounded, size: 56, color: color.withValues(alpha: 0.4)),
                    const SizedBox(height: 14),
                    Text(
                      'ASI Eksklusif',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif tanpa\nmakanan tambahan apapun.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
                    ),
                  ],
                ),
              )
            else
              ...guides.map((card) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _MpasiCardWidget(card: card),
                  )),
          ],
        ),
      ),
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
    return AnimatedContainer(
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
                      decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(14)),
                      child: Icon(c.icon, color: c.color, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(100)),
                            child: Text(
                              c.stage,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: c.color),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.title,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A0A12)),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: c.color, size: 28),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _InfoChip(icon: Icons.timer_outlined, label: c.duration, color: c.color),
                    const SizedBox(width: 12),
                    _InfoChip(icon: Icons.bar_chart_rounded, label: c.difficulty, color: c.color),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.restaurant_rounded, size: 14, color: c.color),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          c.nutrition,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.color),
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
                  Text('Langkah-langkah:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.color)),
                  const SizedBox(height: 10),
                  ...c.steps.asMap().entries.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle),
                                child: Center(
                                  child: Text(
                                    '${e.key + 1}',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.color),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  e.value,
                                  style: const TextStyle(fontSize: 13, color: Color(0xFF444444), height: 1.4),
                                ),
                              ),
                            ],
                          ),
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

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF888888)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
      ],
    );
  }
}
