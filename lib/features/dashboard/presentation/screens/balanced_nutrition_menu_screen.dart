import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';

class BalancedNutritionMenuScreen extends StatefulWidget {
  const BalancedNutritionMenuScreen({super.key});

  @override
  State<BalancedNutritionMenuScreen> createState() => _BalancedNutritionMenuScreenState();
}

class _BalancedNutritionMenuScreenState extends State<BalancedNutritionMenuScreen> {
  int _selectedAgeGroup = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _rekomendasiGizi = [];

  // Age group colors
  static const _ageTeal = Color(0xFF00796B);
  static const _ageTealBg = Color(0xFFE0F2F1);
  static const _agePink = Color(0xFFD81B60);
  static const _agePinkBg = Color(0xFFFCE4EC);
  static const _ageOrange = Color(0xFFEF6C00);
  static const _ageOrangeBg = Color(0xFFFFF3E0);
  static const _ageBlue = Color(0xFF1565C0);
  static const _ageBlueBg = Color(0xFFE3F2FD);
  static const _ageGreen = Color(0xFF2E7D32);
  static const _ageGreenBg = Color(0xFFF1F8E9);

  static const _ageGroupColors = [
    (_ageTeal, _ageTealBg),
    (_agePink, _agePinkBg),
    (_ageOrange, _ageOrangeBg),
    (_ageBlue, _ageBlueBg),
    (_ageGreen, _ageGreenBg),
  ];

  static const _ageGroupLabels = [
    '0–5 Bulan',
    '6–8 Bulan',
    '9–11 Bulan',
    '12–23 Bulan',
    '≥ 24 Bulan',
  ];

  static const _ageGroupIcons = [
    Icons.water_drop_rounded,
    Icons.blender_rounded,
    Icons.restaurant_rounded,
    Icons.child_care_rounded,
    Icons.dinner_dining_rounded,
  ];

  // Food component colors
  static const _foodProteinHewani = Color(0xFFE53935);
  static const _foodMakananPokok = Color(0xFF8E24AA);
  static const _foodProteinNabati = Color(0xFFFF6F00);
  static const _foodLemak = Color(0xFF039BE5);
  static const _foodBuahSayur = Color(0xFF43A047);
  static const _foodBadgePrioritas = Color(0xFFFFD600);

  @override
  void initState() {
    super.initState();
    _loadNutritionData();
  }

  Future<void> _loadNutritionData() async {
    try {
      final raw = await rootBundle.loadString('assets/growmondata.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final rekomendasiGizi = json['rekomendasi_gizi'] as List;
      setState(() {
        _rekomendasiGizi = rekomendasiGizi.cast<Map<String, dynamic>>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic>? _getNutritionData(int index) {
    if (index < _rekomendasiGizi.length) {
      return _rekomendasiGizi[index];
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = _ageGroupColors[_selectedAgeGroup];
    final color = colors.$1;
    final bg = colors.$2;
    final icon = _ageGroupIcons[_selectedAgeGroup];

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
          'Menu Gizi Seimbang',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Age group selector
                  SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _ageGroupLabels.length,
                      itemBuilder: (ctx, i) {
                        final isSelected = i == _selectedAgeGroup;
                        final c = _ageGroupColors[i].$1;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedAgeGroup = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: isSelected ? c : Colors.white,
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(
                                  color: isSelected ? c : const Color(0xFFE0E0E0)),
                            ),
                            child: Center(
                              child: Text(
                                _ageGroupLabels[i],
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
                  const SizedBox(height: 20),

                  // Content
                  _buildContent(color, bg, icon),
                ],
              ),
            ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.nutrition),
    );
  }

  Widget _buildContent(Color color, Color bg, IconData icon) {
    final nutritionData = _getNutritionData(_selectedAgeGroup);

    // 0-5 months - ASI only
    if (_selectedAgeGroup == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner(
            icon: icon,
            label: _ageGroupLabels[0],
            note: 'ASI eksklusif — tidak diperlukan makanan tambahan.',
            color: color,
            bg: bg,
          ),
          const SizedBox(height: 16),
          _buildAsiOnlyCard(color, bg),
          const SizedBox(height: 16),
          _buildCatatanSection(
            nutritionData?['catatan_khusus'] as List<dynamic>? ?? [],
            color,
            bg,
          ),
          const SizedBox(height: 16),
          _buildSourceFooter(nutritionData?['sumber'] ?? 'Buku KIA 2024'),
        ],
      );
    }

    // ≥ 24 months - placeholder
    if (_selectedAgeGroup == 4) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner(
            icon: icon,
            label: _ageGroupLabels[4],
            note: 'Makanan keluarga lengkap, 3× makan + 2× snack sehat.',
            color: color,
            bg: bg,
          ),
          const SizedBox(height: 16),
          _buildAsiOnlyCard(color, bg, title: 'Makanan Keluarga'),
          const SizedBox(height: 16),
          _buildSourceFooter('Buku KIA 2024'),
        ],
      );
    }

    // 6-8, 9-11, 12-23 months - full content
    final komponenMakanan = nutritionData?['komponen_makanan'] as Map<String, dynamic>?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Info Banner
        _buildInfoBanner(
          icon: icon,
          label: _ageGroupLabels[_selectedAgeGroup],
          note: _getNoteForGroup(nutritionData),
          color: color,
          bg: bg,
        ),
        const SizedBox(height: 20),

        // Panduan Gizi
        _buildPanduanGiziSection(nutritionData, color, bg),
        const SizedBox(height: 20),

        // Komponen Makanan
        if (komponenMakanan != null) ...[
          Text(
            'Komponen Makanan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 12),
          _buildKomponenMakananSection(komponenMakanan),
          const SizedBox(height: 20),
        ],

        // Makanan yang Dihindari
        if ((nutritionData?['makanan_dihindari'] as List<dynamic>?)?.isNotEmpty ?? false) ...[
          _buildMakananDihindariSection(
            (nutritionData?['makanan_dihindari'] as List<dynamic>).cast<String>(),
            color,
            bg,
          ),
          const SizedBox(height: 16),
        ],

        // Catatan Penting
        if ((nutritionData?['catatan_khusus'] as List<dynamic>?)?.isNotEmpty ?? false) ...[
          _buildCatatanSection(
            (nutritionData?['catatan_khusus'] as List<dynamic>),
            color,
            bg,
          ),
          const SizedBox(height: 16),
        ],

        // Footer Sumber
        _buildSourceFooter(nutritionData?['sumber'] ?? 'Buku KIA 2024'),
      ],
    );
  }

  String _getNoteForGroup(Map<String, dynamic>? data) {
    if (data == null) return '';
    final tekstur = data['tekstur'] ?? '';
    final energi = data['energi_mpasi_per_hari_kkal'];
    if (energi != null) {
      return 'Tekstur: $tekstur | Energi: $energi kkal/hari dari MPASI';
    }
    return 'Tekstur: $tekstur';
  }

  Widget _buildInfoBanner({
    required IconData icon,
    required String label,
    required String note,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Usia $label',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  note,
                  style: TextStyle(
                    fontSize: 12,
                    color: color.withValues(alpha: 0.75),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAsiOnlyCard(Color color, Color bg, {String title = 'ASI Eksklusif'}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Icon(Icons.water_drop_rounded, size: 56, color: color.withValues(alpha: 0.4)),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildPanduanGiziSection(Map<String, dynamic>? data, Color color, Color bg) {
    if (data == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                'Panduan Gizi Harian',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildGiziInfoRow(
            'Jenis Makanan',
            data['jenis_makanan'] ?? '',
            Icons.restaurant_rounded,
            color,
          ),
          _buildGiziInfoRow(
            'Frekuensi Menyui',
            data['frekuensi_menyusui'] ?? '',
            Icons.schedule_rounded,
            color,
          ),
          if (data['takaran_mpasi_per_sekali_makan'] != null)
            _buildGiziInfoRow(
              'Takaran per Makan',
              data['takaran_mpasi_per_sekali_makan'],
              Icons.straighten_rounded,
              color,
            ),
          if (data['tekstur'] != null)
            _buildGiziInfoRow(
              'Tekstur',
              data['tekstur'],
              Icons.texture_rounded,
              color,
            ),
          if (data['energi_mpasi_per_hari_kkal'] != null)
            _buildGiziInfoRow(
              'Energi MPASI',
              '${data['energi_mpasi_per_hari_kkal']} kkal/hari',
              Icons.local_fire_department_rounded,
              color,
            ),
          if (data['kebutuhan_cairan_ml_per_hari'] != null)
            _buildGiziInfoRow(
              'Kebutuhan Cairan',
              '${data['kebutuhan_cairan_ml_per_hari']} ml/hari',
              Icons.water_drop_rounded,
              color,
            ),
        ],
      ),
    );
  }

  Widget _buildGiziInfoRow(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF888888),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A0A12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKomponenMakananSection(Map<String, dynamic> komponen) {
    return Column(
      children: [
        _buildKomponenCard(
          title: 'Protein Hewani',
          subtitle: 'DIPRIORITASKAN',
          items: _getListFromMap(komponen['protein_hewani_prioritas']),
          color: _foodProteinHewani,
          bg: const Color(0xFFFFEBEE),
          icon: Icons.food_bank_rounded,
          isPrioritas: true,
        ),
        const SizedBox(height: 10),
        _buildKomponenCard(
          title: 'Makanan Pokok',
          subtitle: 'Sumber Karbohidrat',
          items: _getListFromMap(komponen['makanan_pokok']),
          color: _foodMakananPokok,
          bg: const Color(0xFFF3E5F5),
          icon: Icons.rice_bowl_rounded,
          isPrioritas: false,
        ),
        const SizedBox(height: 10),
        _buildKomponenCard(
          title: 'Protein Nabati',
          subtitle: 'Pelengkap Protein',
          items: _getListFromMap(komponen['protein_nabati']),
          color: _foodProteinNabati,
          bg: const Color(0xFFFFF3E0),
          icon: Icons.grass_rounded,
          isPrioritas: false,
        ),
        const SizedBox(height: 10),
        _buildKomponenCard(
          title: 'Lemak',
          subtitle: 'Sumber Energi Tambahan',
          items: _getListFromMap(komponen['lemak']),
          color: _foodLemak,
          bg: const Color(0xFFE1F5FE),
          icon: Icons.water_drop_rounded,
          isPrioritas: false,
        ),
        const SizedBox(height: 10),
        _buildKomponenCard(
          title: 'Buah & Sayur',
          subtitle: 'Vitamin A dan C',
          items: _getListFromMap(komponen['buah_sayur_vitamin_A_C']),
          color: _foodBuahSayur,
          bg: const Color(0xFFE8F5E9),
          icon: Icons.apple_rounded,
          isPrioritas: false,
        ),
      ],
    );
  }

  List<String> _getListFromMap(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.cast<String>();
    return [];
  }

  Widget _buildKomponenCard({
    required String title,
    required String subtitle,
    required List<String> items,
    required Color color,
    required Color bg,
    required IconData icon,
    required bool isPrioritas,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(color: color, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                          if (isPrioritas) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _foodBadgePrioritas,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'DIUTAMAKAN',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1A0A12),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF888888),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: items.map((item) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMakananDihindariSection(List<String> makanan, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 20),
              SizedBox(width: 8),
              Text(
                'Makanan yang Dihindari',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFD32F2F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: makanan
                .map((item) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB71C1C),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCatatanSection(List<dynamic> catatan, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.note_alt_outlined, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                'Catatan Penting',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...catatan.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.only(top: 6),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.toString(),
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
    );
  }

  Widget _buildSourceFooter(String sumber) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Sumber: $sumber',
          style: const TextStyle(
            fontSize: 11,
            fontStyle: FontStyle.italic,
            color: Color(0xFF888888),
          ),
        ),
      ),
    );
  }
}