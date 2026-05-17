import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/route_names.dart';
import 'package:url_launcher/url_launcher.dart';

class MpasiGuideScreen extends StatefulWidget {
  const MpasiGuideScreen({super.key});

  @override
  State<MpasiGuideScreen> createState() => _MpasiGuideScreenState();
}

class _MpasiGuideScreenState extends State<MpasiGuideScreen> {
  int _selectedGroup = 0;

  static const _ageGroups = [
    _AgeGroup(
      label: '0–5 Bln',
      fullLabel: '0–5 Bulan',
      note: 'ASI eksklusif, tidak perlu makanan tambahan.',
      color: Color(0xFF00897B),
      bg: Color(0xFFE0F2F1),
      icon: Icons.water_drop_rounded,
      guides: [],
    ),
    _AgeGroup(
      label: '6–8 Bln',
      fullLabel: '6–8 Bulan',
      note: 'MPASI awal: tekstur halus/puree, 2–3× sehari.',
      color: Color(0xFFF57C00),
      bg: Color(0xFFFFF8E1),
      icon: Icons.blender_rounded,
      guides: [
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
          nutrition: '~85 kkal | Protein 6g | Vit A tinggi',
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
          nutrition: '~110 kkal | Lemak baik | Kalium tinggi',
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
            '3 sdm beras merah, masak jadi bubur',
            '30g tempe, kukus & haluskan',
            'Campurkan tempe halus ke bubur panas',
            'Tambahkan 1 sdt minyak kelapa murni',
            'Saring atau blender, sajikan hangat',
          ],
          nutrition: '~95 kkal | Protein nabati | Serat tinggi',
          color: Color(0xFF795548),
          bg: Color(0xFFEFEBE9),
          icon: Icons.grain_rounded,
        ),
        _MpasiCard(
          stage: '6–8 Bulan',
          title: 'Puree Kentang Hati Ayam',
          duration: '25 menit',
          difficulty: 'Mudah',
          steps: [
            '1 buah kentang sedang, kukus & haluskan',
            '30g hati ayam, rebus & blender halus',
            'Campur kentang + hati ayam',
            'Encerkan dengan kaldu bening',
            'Saring halus, sajikan hangat',
          ],
          nutrition: '~100 kkal | Zat Besi tinggi | Vit A',
          color: Color(0xFFE91E8C),
          bg: Color(0xFFFCE4EC),
          icon: Icons.soup_kitchen_rounded,
        ),
      ],
    ),
    _AgeGroup(
      label: '9–11 Bln',
      fullLabel: '9–11 Bulan',
      note: 'Tekstur cincang halus, 3× makan + 1–2× snack.',
      color: Color(0xFF00897B),
      bg: Color(0xFFE0F2F1),
      icon: Icons.restaurant_rounded,
      guides: [
        _MpasiCard(
          stage: '9–11 Bulan',
          title: 'Tim Ikan Kakap Bayam',
          duration: '25 menit',
          difficulty: 'Mudah',
          steps: [
            '80g ikan kakap fillet, bebas duri',
            '3 lembar daun bayam, cuci bersih',
            '3 sdm nasi putih',
            'Kukus ikan + bayam 8 menit',
            'Tumbuk kasar, campur nasi, sajikan',
          ],
          nutrition: '~120 kkal | Protein 10g | Zat Besi tinggi',
          color: Color(0xFF00897B),
          bg: Color(0xFFE0F2F1),
          icon: Icons.set_meal_rounded,
        ),
        _MpasiCard(
          stage: '9–11 Bulan',
          title: 'Finger Food Kukis Oat',
          duration: '20 menit',
          difficulty: 'Mudah',
          steps: [
            '50g oatmeal, haluskan',
            '1 buah pisang matang, lumatkan',
            'Campur hingga adonan rata',
            'Bentuk kecil-kecil, panggang 180°C 15 mnt',
            'Dinginkan sebelum diberikan ke bayi',
          ],
          nutrition: '~85 kkal | Karbohidrat kompleks | Kalium',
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
            '50g tahu putih, potong kecil',
            '1 buah wortel, parut kasar',
            '4 sdm nasi setengah matang',
            'Tim semua bahan + 150ml kaldu ayam',
            'Tim hingga matang & lembut',
          ],
          nutrition: '~105 kkal | Protein nabati | Beta-karoten',
          color: Color(0xFFE91E8C),
          bg: Color(0xFFFCE4EC),
          icon: Icons.restaurant_rounded,
        ),
        _MpasiCard(
          stage: '9–11 Bulan',
          title: 'Bubur Kacang Hijau',
          duration: '30 menit',
          difficulty: 'Mudah',
          steps: [
            '50g kacang hijau, rendam 2 jam',
            'Rebus hingga lunak & mekar',
            'Haluskan dengan blender',
            'Tambahkan 100ml susu UHT',
            'Masak lagi sebentar, sajikan hangat',
          ],
          nutrition: '~130 kkal | Protein nabati | Folat tinggi',
          color: Color(0xFF2E7D32),
          bg: Color(0xFFE8F5E9),
          icon: Icons.grain_rounded,
        ),
      ],
    ),
    _AgeGroup(
      label: '12–23 Bln',
      fullLabel: '12–23 Bulan',
      note: 'Makanan keluarga tekstur lunak, 3× makan + 2× snack.',
      color: Color(0xFF1565C0),
      bg: Color(0xFFE3F2FD),
      icon: Icons.child_care_rounded,
      guides: [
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
          nutrition: '~150 kkal | Zat Besi 7mg | Vit A sangat tinggi',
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
            '80g dada ayam, potong kecil',
            '1 buah wortel, potong dadu kecil',
            '2 kuntum brokoli, potong kecil',
            '3 sdm kentang potong kecil',
            'Rebus semua + kaldu hingga lunak',
          ],
          nutrition: '~140 kkal | Protein 12g | Multi-vitamin',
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
          nutrition: '~130 kkal | Protein lengkap | Zat Besi',
          color: Color(0xFF558B2F),
          bg: Color(0xFFF1F8E9),
          icon: Icons.egg_alt_rounded,
        ),
        _MpasiCard(
          stage: '12–23 Bulan',
          title: 'Bubur Ayam Oatmeal',
          duration: '20 menit',
          difficulty: 'Mudah',
          steps: [
            '4 sdm oatmeal, rendam air panas',
            '50g ayam cincang, tumis bumbu',
            'Campur oatmeal + ayam',
            'Tambahkan kaldu secukupnya',
            'Masak hingga creamy, tambahkan daun bawang',
          ],
          nutrition: '~160 kkal | Protein 14g | Serat',
          color: Color(0xFFF57C00),
          bg: Color(0xFFFFF8E1),
          icon: Icons.breakfast_dining_rounded,
        ),
      ],
    ),
    _AgeGroup(
      label: '≥ 24 Bln',
      fullLabel: '≥ 24 Bulan',
      note: 'Makanan keluarga lengkap, 3× makan + 2× snack sehat.',
      color: Color(0xFF558B2F),
      bg: Color(0xFFF1F8E9),
      icon: Icons.dinner_dining_rounded,
      guides: [
        _MpasiCard(
          stage: '≥ 24 Bulan',
          title: 'Nasi Ayam Kecap + Sayur',
          duration: '30 menit',
          difficulty: 'Sedang',
          steps: [
            '100g ayam, marinasi kecap + bawang',
            'Goreng ayam hingga kekuningan',
            'Tumis sayur (wortel, buncis, jagung)',
            '1 porsi nasi putih hangat',
            'Sajikan dengan sup bening',
          ],
          nutrition: '~280 kkal | Protein 22g | Multi-mineral',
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
            'Tambahkan potongan mangga/pisang',
            'Beri 1 sdt madu untuk anak >1 tahun',
          ],
          nutrition: '~250 kkal | Serat tinggi | Kalsium | Vit C',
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
            'Saring kaldu, suwir ayam',
            'Rebus bihun, tauge & kol sebentar',
            'Tata bihun + ayam dalam mangkuk',
            'Siram kaldu panas, taburi bawang goreng',
          ],
          nutrition: '~220 kkal | Protein 18g | Elektrolit alami',
          color: Color(0xFF1565C0),
          bg: Color(0xFFE3F2FD),
          icon: Icons.ramen_dining_rounded,
        ),
        _MpasiCard(
          stage: '≥ 24 Bulan',
          title: 'Mie Sayur Telur',
          duration: '20 menit',
          difficulty: 'Mudah',
          steps: [
            '1 porsi mie telur, rebus & tiriskan',
            '1 butir telur, orak-arik',
            'Tumis wortel, brokoli, paprika',
            'Campur semua + kecap & saus tiram sedikit',
            'Sajikan hangat, jangan terlalu asin',
          ],
          nutrition: '~260 kkal | Karbohidrat | Protein | Serat',
          color: Color(0xFF558B2F),
          bg: Color(0xFFF1F8E9),
          icon: Icons.dinner_dining_rounded,
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final group = _ageGroups[_selectedGroup];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.dashboard);
            }
          },
        ),
        title: Text(
          'Panduan Resep MPASI',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // ── Age Group Tabs ────────────────────────────────────────────────
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _ageGroups.length,
                itemBuilder: (ctx, i) {
                  final isSelected = i == _selectedGroup;
                  final c = _ageGroups[i].color;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedGroup = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? c : Colors.white,
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: isSelected ? c : const Color(0xFFE0E0E0),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          _ageGroups[i].label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : const Color(0xFF888888),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          // ── Content ───────────────────────────────────────────────────────
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  alignment: Alignment.topCenter,
                  children: <Widget>[
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              child: _buildContent(group),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.mpasi),
    );
  }

  Widget _buildContent(_AgeGroup group) {
    return SingleChildScrollView(
      key: ValueKey(_selectedGroup),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: group.bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: group.color.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: group.color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(group.icon, color: group.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Usia ${group.fullLabel}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: group.color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        group.note,
                        style: TextStyle(
                          fontSize: 12,
                          color: group.color.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (group.guides.isNotEmpty)
            GestureDetector(
              onTap: () async {
                final query = 'panduan mpasi bayi usia ${group.fullLabel}'.replaceAll(' ', '+');
                final url = Uri.parse('https://www.youtube.com/results?search_query=$query');
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCDD2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.play_circle_fill_rounded, color: Color(0xFFD32F2F), size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tutorial MPASI Usia ${group.fullLabel}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFC62828),
                        ),
                      ),
                    ),
                    const Icon(Icons.open_in_new_rounded, color: Color(0xFFD32F2F), size: 16),
                  ],
                ),
              ),
            ),
          // Resep list
          if (group.guides.isEmpty)
            _buildAsiCard(group)
          else
            ...group.guides.map(
              (card) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _MpasiCardWidget(card: card),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAsiCard(_AgeGroup group) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Icon(Icons.water_drop_rounded, size: 56, color: group.color.withValues(alpha: 0.4)),
          const SizedBox(height: 14),
          Text(
            'ASI Eksklusif',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: group.color),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif tanpa\nmakanan tambahan apapun.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
          ),
        ],
      ),
    );
  }
}

// ── Data Models ──────────────────────────────────────────────────────────────
class _AgeGroup {
  final String label, fullLabel, note;
  final Color color, bg;
  final IconData icon;
  final List<_MpasiCard> guides;
  const _AgeGroup({
    required this.label,
    required this.fullLabel,
    required this.note,
    required this.color,
    required this.bg,
    required this.icon,
    required this.guides,
  });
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

// ── Card Widget ───────────────────────────────────────────────────────────────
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
          // Header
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
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                    GestureDetector(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        color: c.color,
                        size: 28,
                      ),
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
          // Steps (expanded)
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
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.color),
                  ),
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
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final query = 'resep cara membuat mpasi ${c.title}'.replaceAll(' ', '+');
                        final url = Uri.parse('https://www.youtube.com/results?search_query=$query');
                        if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                        }
                      },
                      icon: const Icon(Icons.play_circle_fill_rounded, size: 20),
                      label: const Text('Cari Video Tutorial Resep'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD32F2F),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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