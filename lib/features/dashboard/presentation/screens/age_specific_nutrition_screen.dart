import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class AgeSpecificNutritionScreen extends StatefulWidget {
  final int ageMonths;
  final DateTime? birthDate;
  const AgeSpecificNutritionScreen({super.key, required this.ageMonths, this.birthDate});

  @override
  State<AgeSpecificNutritionScreen> createState() => _AgeSpecificNutritionScreenState();
}

class _AgeSpecificNutritionScreenState extends State<AgeSpecificNutritionScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final jsonString = await rootBundle.loadString('assets/growmondata.json');
    final decoded = json.decode(jsonString) as Map<String, dynamic>;
    setState(() {
      _data = decoded;
      _loading = false;
    });
  }

  int get _effectiveAgeMonths {
    if (widget.birthDate != null) {
      final birth = widget.birthDate!;
      final ref = DateTime.now();
      int months = (ref.year - birth.year) * 12 + (ref.month - birth.month);
      if (ref.day < birth.day) {
        months--;
      }
      if (months == 6) {
        if (ref.day > birth.day) {
          return 6;
        } else {
          return 5;
        }
      }
      return months;
    }
    return widget.ageMonths;
  }

  Map<String, dynamic>? _getRekomendasiGiziByAge() {
    if (_data == null) return null;
    final list = _data!['rekomendasi_gizi'] as List? ?? [];
    for (final item in list) {
      final minAge = item['usia_bulan_min'] as int? ?? 0;
      final maxAge = item['usia_bulan_max'] as int? ?? 0;
      if (_effectiveAgeMonths >= minAge && _effectiveAgeMonths <= maxAge) {
        return item as Map<String, dynamic>;
      }
    }
    return null;
  }

  Color _getGroupColor() {
    if (_effectiveAgeMonths < 6) return const Color(0xFF00796B);
    if (_effectiveAgeMonths < 9) return const Color(0xFFD81B60);
    if (_effectiveAgeMonths < 12) return const Color(0xFFEF6C00);
    if (_effectiveAgeMonths < 24) return const Color(0xFF1565C0);
    return const Color(0xFF2E7D32);
  }

  Color _getGroupBg() {
    if (_effectiveAgeMonths < 6) return const Color(0xFFE0F2F1);
    if (_effectiveAgeMonths < 9) return const Color(0xFFFCE4EC);
    if (_effectiveAgeMonths < 12) return const Color(0xFFFFF3E0);
    if (_effectiveAgeMonths < 24) return const Color(0xFFE3F2FD);
    return const Color(0xFFF1F8E9);
  }

  Color _getKomponenColor(int index) {
    const colors = [
      Color(0xFFE53935),
      Color(0xFF8E24AA),
      Color(0xFF039BE5),
      Color(0xFF43A047),
      Color(0xFFFF6F00),
    ];
    return colors[index % colors.length];
  }

  IconData _getGroupIcon() {
    if (_effectiveAgeMonths < 6) return Icons.water_drop_rounded;
    if (_effectiveAgeMonths < 9) return Icons.blender_rounded;
    if (_effectiveAgeMonths < 12) return Icons.restaurant_rounded;
    if (_effectiveAgeMonths < 24) return Icons.child_care_rounded;
    return Icons.dinner_dining_rounded;
  }

  String _getGroupLabel() {
    if (_effectiveAgeMonths < 6) return '0–6 Bulan';
    if (_effectiveAgeMonths < 9) return '6–8 Bulan';
    if (_effectiveAgeMonths < 12) return '9–11 Bulan';
    if (_effectiveAgeMonths < 24) return '12–23 Bulan';
    return '≥ 24 Bulan';
  }

  bool _isAsiOnly() => _effectiveAgeMonths < 6;

  @override
  Widget build(BuildContext context) {
    final color = _getGroupColor();
    final bg = _getGroupBg();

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
          'Rekomendasi Gizi',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(color, bg),
                  const SizedBox(height: 12),
                  _buildYouTubeCtaCard(color, bg),
                  if (_isAsiOnly())
                    _buildAsiCard(color)
                  else
                    _buildNutritionGuide(color, bg),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(Color color, Color bg) {
    final data = _getRekomendasiGiziByAge();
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
            child: Icon(_getGroupIcon(), color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Usia ${_getGroupLabel()}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data?['label'] as String? ?? '',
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

  Widget _buildAsiCard(Color color) {
    final data = _getRekomendasiGiziByAge();
    final catatan = (data?['catatan_khusus'] as List?)?.cast<String>() ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
            'ASI Eksklusif',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          _buildInfoRow(color, Icons.restaurant_rounded, 'Jenis Makanan', data?['jenis_makanan'] as String? ?? 'ASI saja'),
          _buildInfoRow(color, Icons.schedule_rounded, 'Frekuensi Menyusui', data?['frekuensi_menyusui'] as String? ?? '-'),
          _buildInfoRow(color, Icons.water_drop_rounded, 'Rekomendasi Cairan', data?['rekomendasi_cairan'] as String? ?? '-'),
          if (catatan.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Catatan Penting',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
            ),
            const SizedBox(height: 8),
            ...catatan.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(c, style: const TextStyle(fontSize: 12, color: Color(0xFF666666), height: 1.4))),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(Color color, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 13, color: Color(0xFF444444), height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionGuide(Color color, Color bg) {
    final data = _getRekomendasiGiziByAge();
    final sumber = data?['sumber'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPanduanSection(color, bg, data),
        const SizedBox(height: 20),
        if (data?['komponen_makanan'] != null) ...[
          _buildKomponenSection(color, bg, data!),
          const SizedBox(height: 20),
        ],
        if (data?['makanan_dihindari'] != null) ...[
          _buildMakananDihindariSection(color, bg, data!),
        ],
        if (data?['catatan_khusus'] != null) ...[
          const SizedBox(height: 20),
          _buildCatatanSection(color, data!),
        ],
        if (sumber.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSumberSection(color, sumber),
        ],
      ],
    );
  }

  Widget _buildPanduanSection(Color color, Color bg, Map<String, dynamic>? data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Panduan Pemberian Makan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              _buildInfoRowItem(color, bg, Icons.restaurant_rounded, 'Jenis Makanan',
                data?['jenis_makanan'] as String? ?? '-'),
              const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
              _buildInfoRowItem(color, bg, Icons.schedule_rounded, 'Frekuensi Menyusui',
                data?['frekuensi_menyusui'] as String? ?? '-'),
              if (data?['takaran_mpasi_per_sekali_makan'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
                _buildInfoRowItem(color, bg, Icons.scale_rounded, 'Takaran per Makan',
                  data!['takaran_mpasi_per_sekali_makan'] as String? ?? '-'),
              ],
              if (data?['frekuensi_mpasi'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
                _buildInfoRowItem(color, bg, Icons.timer_outlined, 'Frekuensi MPASI',
                  data!['frekuensi_mpasi'] as String? ?? '-'),
              ],
              if (data?['tekstur'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
                _buildInfoRowItem(color, bg, Icons.texture_rounded, 'Tekstur',
                  data!['tekstur'] as String? ?? '-'),
              ],
              if (data?['energi_mpasi_per_hari_kkal'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
                _buildInfoRowItem(color, bg, Icons.bolt_rounded, 'Energi dari MPASI',
                  '${data!['energi_mpasi_per_hari_kkal']} kkal/hari'),
              ],
              if (data?['kebutuhan_cairan_ml_per_hari'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
                _buildInfoRowItem(color, bg, Icons.water_drop_rounded, 'Kebutuhan Cairan',
                  '${data!['kebutuhan_cairan_ml_per_hari']} ml/hari'),
              ],
              if (data?['kontribusi_gizi'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF5E5EC)),
                _buildInfoRowItem(color, bg, Icons.pie_chart_rounded, 'Kontribusi Gizi',
                  'MPASI ${data!['kontribusi_gizi']['dari_mpasi_persen']}% | ASI ${data['kontribusi_gizi']['dari_asi_persen']}%'),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRowItem(Color color, Color bg, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.5),
                ),
                const SizedBox(height: 3),
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A0A12))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKomponenSection(Color color, Color bg, Map<String, dynamic> data) {
    final komponen = data['komponen_makanan'] as Map<String, dynamic>? ?? {};

    final komponenList = <MapEntry<String, dynamic>>[];
    if (komponen['makanan_pokok'] != null) komponenList.add(MapEntry('makanan_pokok', komponen['makanan_pokok']));
    if (komponen['protein_hewani_prioritas'] != null) komponenList.add(MapEntry('protein_hewani_prioritas', komponen['protein_hewani_prioritas']));
    if (komponen['protein_nabati'] != null) komponenList.add(MapEntry('protein_nabati', komponen['protein_nabati']));
    if (komponen['lemak'] != null) komponenList.add(MapEntry('lemak', komponen['lemak']));
    if (komponen['buah_sayur_vitamin_A_C'] != null) komponenList.add(MapEntry('buah_sayur_vitamin_A_C', komponen['buah_sayur_vitamin_A_C']));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Komponen Makanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 12),
        ...komponenList.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final itemColor = _getKomponenColor(index);
          final itemBg = HSLColor.fromColor(itemColor).withLightness(0.92).toColor();

          final title = switch (item.key) {
            'makanan_pokok' => 'Makanan Pokok',
            'protein_hewani_prioritas' => 'Protein Hewani',
            'protein_nabati' => 'Protein Nabati',
            'lemak' => 'Lemak',
            'buah_sayur_vitamin_A_C' => 'Buah & Sayur',
            _ => item.key,
          };

          final icon = switch (item.key) {
            'makanan_pokok' => Icons.grain_rounded,
            'protein_hewani_prioritas' => Icons.egg_alt_rounded,
            'protein_nabati' => Icons.grass_rounded,
            'lemak' => Icons.water_drop_outlined,
            'buah_sayur_vitamin_A_C' => Icons.eco_rounded,
            _ => Icons.restaurant_rounded,
          };

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: itemColor.withValues(alpha: 0.3)),
                boxShadow: [BoxShadow(color: itemColor.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: itemBg, borderRadius: BorderRadius.circular(12)),
                        child: Icon(icon, color: itemColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: itemColor),
                            ),
                            if (item.key == 'protein_hewani_prioritas')
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: itemColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'DIUTAMAKAN',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: itemColor),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (item.value as List).cast<String>().take(7).map((c) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: itemBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: itemColor.withValues(alpha: 0.2)),
                      ),
                      child: Text(c, style: TextStyle(fontSize: 12, color: itemColor, fontWeight: FontWeight.w500)),
                    )).toList(),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMakananDihindariSection(Color color, Color bg, Map<String, dynamic> data) {
    final makanan = (data['makanan_dihindari'] as List?)?.cast<String>() ?? [];
    if (makanan.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: Colors.red.shade100, borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.warning_rounded, color: Colors.red.shade700, size: 16),
            ),
            const SizedBox(width: 10),
            Text('Makanan yang Dihindari', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.red.shade200),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: makanan.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 6), decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(m, style: const TextStyle(fontSize: 12, color: Color(0xFF444444), height: 1.4))),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCatatanSection(Color color, Map<String, dynamic> data) {
    final catatan = (data['catatan_khusus'] as List?)?.cast<String>() ?? [];
    if (catatan.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.info_rounded, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Text('Catatan Penting', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: catatan.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(c, style: const TextStyle(fontSize: 12, color: Color(0xFF666666), height: 1.4))),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSumberSection(Color color, String sumber) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.source_rounded, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Sumber: $sumber',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openYouTube(String query) async {
    final encoded = Uri.encodeComponent(query);
    final appUrl = Uri.parse('youtube://www.youtube.com/results?search_query=$encoded');
    final webUrl = Uri.parse('https://www.youtube.com/results?search_query=$encoded');

    try {
      final canLaunch = await canLaunchUrl(appUrl);
      if (canLaunch) {
        await launchUrl(appUrl, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    }
  }

  String _getYouTubeQuery() {
    final age = _effectiveAgeMonths;
    if (age < 6) return 'cara menyusui bayi baru lahir asi eksklusif';
    if (age < 9) return 'resep mpasi 6-8 bulan homemade padat gizi';
    if (age < 12) return 'resep mpasi 9-11 bulan padat gizi lengkap';
    if (age < 24) return 'menu keluarga 12-23 bulan recipes sehat';
    return 'resep makanan sehat balita diatas 2 tahun';
  }

  Widget _buildYouTubeCtaCard(Color color, Color bg) {
    if (_effectiveAgeMonths < 6) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _openYouTube(_getYouTubeQuery()),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFB71C1C),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB71C1C).withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: FaIcon(
                    FontAwesomeIcons.youtube,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tutorial Video Gizi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tonton video tutorial pemberian gizi seimbang di YouTube resmi.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}