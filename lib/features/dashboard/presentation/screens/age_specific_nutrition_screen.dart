import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/avatar_utils.dart';

class AgeSpecificNutritionScreen extends StatefulWidget {
  final int ageMonths;
  final DateTime? birthDate;
  const AgeSpecificNutritionScreen({super.key, required this.ageMonths, this.birthDate});

  @override
  State<AgeSpecificNutritionScreen> createState() => _AgeSpecificNutritionScreenState();
}

class _AgeSpecificNutritionScreenState extends State<AgeSpecificNutritionScreen> with TickerProviderStateMixin {
  Map<String, dynamic>? _data;
  bool _loading = true;
  late AnimationController _shimmerCtrl;

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _loadData();
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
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

  _AgeTheme _getAgeTheme() {
    final age = _effectiveAgeMonths;
    if (age < 6) {
      return const _AgeTheme(
        primary: Color(0xFF00796B),
        secondary: Color(0xFF00ACC1),
        background: Color(0xFFF2F9F9),
        cardBg: Color(0xFFE0F2F1),
        gradient: [Color(0xFF00796B), Color(0xFF00ACC1)],
        icon: Icons.water_drop_rounded,
      );
    } else if (age < 9) {
      return const _AgeTheme(
        primary: Color(0xFFD81B60),
        secondary: Color(0xFFEC407A),
        background: Color(0xFFFFF5F8),
        cardBg: Color(0xFFFCE4EC),
        gradient: [Color(0xFFD81B60), Color(0xFFEC407A)],
        icon: Icons.blender_rounded,
      );
    } else if (age < 12) {
      return const _AgeTheme(
        primary: Color(0xFFEF6C00),
        secondary: Color(0xFFFF9800),
        background: Color(0xFFFFFBF5),
        cardBg: Color(0xFFFFF3E0),
        gradient: [Color(0xFFEF6C00), Color(0xFFFF9800)],
        icon: Icons.restaurant_rounded,
      );
    } else if (age < 24) {
      return const _AgeTheme(
        primary: Color(0xFF1565C0),
        secondary: Color(0xFF42A5F5),
        background: Color(0xFFF5F9FD),
        cardBg: Color(0xFFE3F2FD),
        gradient: [Color(0xFF1565C0), Color(0xFF42A5F5)],
        icon: Icons.child_care_rounded,
      );
    } else {
      return const _AgeTheme(
        primary: Color(0xFF2E7D32),
        secondary: Color(0xFF66BB6A),
        background: Color(0xFFF5FBF6),
        cardBg: Color(0xFFF1F8E9),
        gradient: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
        icon: Icons.dinner_dining_rounded,
      );
    }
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
    final theme = _getAgeTheme();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Rekomendasi Gizi',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? _buildLoadingSkeleton()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(theme),
                  const SizedBox(height: 12),
                  _buildYouTubeCtaCard(theme),
                  if (_isAsiOnly())
                    _buildAsiCard(theme)
                  else
                    _buildNutritionGuide(theme),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(_AgeTheme theme) {
    final data = _getRekomendasiGiziByAge();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: theme.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: theme.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(
              theme.icon,
              size: 100,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1.5),
                ),
                child: ClipOval(
                  child: AvatarUtils.childAvatar(
                    ageMonths: _effectiveAgeMonths,
                    width: 56,
                    height: 56,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Usia ${_getGroupLabel()}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data?['label'] as String? ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAsiCard(_AgeTheme theme) {
    final data = _getRekomendasiGiziByAge();
    final catatan = (data?['catatan_khusus'] as List?)?.cast<String>() ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.primary.withValues(alpha: 0.12), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: theme.primary.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(theme.icon, size: 48, color: theme.primary),
          ),
          const SizedBox(height: 14),
          Text(
            'ASI Eksklusif',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: theme.primary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–5 bulan cukup mendapat ASI eksklusif.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.5),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          _buildInfoRow(theme, Icons.restaurant_rounded, 'Jenis Makanan', data?['jenis_makanan'] as String? ?? 'ASI saja'),
          _buildInfoRow(theme, Icons.schedule_rounded, 'Frekuensi Menyusui', data?['frekuensi_menyusui'] as String? ?? '-'),
          _buildInfoRow(theme, Icons.water_drop_rounded, 'Rekomendasi Cairan', data?['rekomendasi_cairan'] as String? ?? '-'),
          if (catatan.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Text(
              'Catatan Penting',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: theme.primary),
            ),
            const SizedBox(height: 8),
            ...catatan.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(color: theme.primary, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c,
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF555555), height: 1.4),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(_AgeTheme theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: theme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: theme.primary, letterSpacing: 0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF1A0A12), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionGuide(_AgeTheme theme) {
    final data = _getRekomendasiGiziByAge();
    final sumber = data?['sumber'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPanduanSection(theme, data),
        const SizedBox(height: 20),
        if (data?['komponen_makanan'] != null) ...[
          _buildKomponenSection(theme, data!),
          const SizedBox(height: 20),
        ],
        if (data?['makanan_dihindari'] != null) ...[
          _buildMakananDihindariSection(theme, data!),
        ],
        if (data?['catatan_khusus'] != null) ...[
          const SizedBox(height: 20),
          _buildCatatanSection(theme, data!),
        ],
        if (sumber.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSumberSection(theme.primary, sumber),
        ],
      ],
    );
  }

  Widget _buildPanduanSection(_AgeTheme theme, Map<String, dynamic>? data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Panduan Pemberian Makan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.primary),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.primary.withValues(alpha: 0.15), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: theme.primary.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildInfoRowItem(theme, Icons.restaurant_rounded, 'Jenis Makanan',
                data?['jenis_makanan'] as String? ?? '-'),
              const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0E0E8)),
              _buildInfoRowItem(theme, Icons.schedule_rounded, 'Frekuensi Menyusui',
                data?['frekuensi_menyusui'] as String? ?? '-'),
              if (data?['takaran_mpasi_per_sekali_makan'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0E0E8)),
                _buildInfoRowItem(theme, Icons.scale_rounded, 'Takaran per Makan',
                  data!['takaran_mpasi_per_sekali_makan'] as String? ?? '-'),
              ],
              if (data?['frekuensi_mpasi'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0E0E8)),
                _buildInfoRowItem(theme, Icons.timer_outlined, 'Frekuensi MPASI',
                  data!['frekuensi_mpasi'] as String? ?? '-'),
              ],
              if (data?['tekstur'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0E0E8)),
                _buildInfoRowItem(theme, Icons.texture_rounded, 'Tekstur',
                  data!['tekstur'] as String? ?? '-'),
              ],
              if (data?['energi_mpasi_per_hari_kkal'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0E0E8)),
                _buildInfoRowItem(theme, Icons.bolt_rounded, 'Energi dari MPASI',
                  '${data!['energi_mpasi_per_hari_kkal']} kkal/hari'),
              ],
              if (data?['kebutuhan_cairan_ml_per_hari'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0E0E8)),
                _buildInfoRowItem(theme, Icons.water_drop_rounded, 'Kebutuhan Cairan',
                  '${data!['kebutuhan_cairan_ml_per_hari']} ml/hari'),
              ],
              if (data?['kontribusi_gizi'] != null) ...[
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0E0E8)),
                _buildInfoRowItem(theme, Icons.pie_chart_rounded, 'Kontribusi Gizi',
                  'MPASI ${data!['kontribusi_gizi']['dari_mpasi_persen']}% | ASI ${data['kontribusi_gizi']['dari_asi_persen']}%'),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRowItem(_AgeTheme theme, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: theme.gradient),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: theme.primary, letterSpacing: 0.5),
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

  Widget _buildKomponenSection(_AgeTheme theme, Map<String, dynamic> data) {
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
        Text(
          'Komponen Makanan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.primary),
        ),
        const SizedBox(height: 12),
        ...komponenList.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final itemColor = _getKomponenColor(index);
          final itemBg = HSLColor.fromColor(itemColor).withLightness(0.96).toColor();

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
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: itemColor.withValues(alpha: 0.15), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: itemColor.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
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
                        decoration: BoxDecoration(
                          color: itemBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: itemColor, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: itemColor),
                            ),
                            if (item.key == 'protein_hewani_prioritas')
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [itemColor, itemColor.withValues(alpha: 0.8)],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'DIUTAMAKAN',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white),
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
                        border: Border.all(color: itemColor.withValues(alpha: 0.15)),
                      ),
                      child: Text(
                        c,
                        style: TextStyle(fontSize: 12, color: itemColor, fontWeight: FontWeight.w700),
                      ),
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

  Widget _buildMakananDihindariSection(_AgeTheme theme, Map<String, dynamic> data) {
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
            Text(
              'Makanan yang Dihindari',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF5F5), Color(0xFFFFF0F0)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.red.shade200, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.red.shade200.withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: makanan.map((m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF553333), height: 1.4),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCatatanSection(_AgeTheme theme, Map<String, dynamic> data) {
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
              decoration: BoxDecoration(
                color: theme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.info_rounded, color: theme.primary, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'Catatan Penting',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.primary.withValues(alpha: 0.15), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: theme.primary.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: catatan.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(color: theme.secondary, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      c,
                      style: const TextStyle(fontSize: 12.5, color: Color(0xFF555555), height: 1.45),
                    ),
                  ),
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
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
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

  Widget _buildYouTubeCtaCard(_AgeTheme theme) {
    if (_effectiveAgeMonths < 6) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _openYouTube(_getYouTubeQuery()),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE52D27), Color(0xFFB31217)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB31217).withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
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
                        color: Colors.white.withValues(alpha: 0.85),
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

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderCardSkeleton(),
          const SizedBox(height: 12),
          _buildAsiCardSkeleton(),
        ],
      ),
    );
  }

  Widget _buildHeaderCardSkeleton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey.shade400, Colors.grey.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(controller: _shimmerCtrl, width: 120, height: 18, borderRadius: 4),
                const SizedBox(height: 8),
                _ShimmerBox(controller: _shimmerCtrl, width: double.infinity, height: 13, borderRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAsiCardSkeleton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade300, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _ShimmerBox(controller: _shimmerCtrl, width: 80, height: 80, borderRadius: 100),
          const SizedBox(height: 14),
          _ShimmerBox(controller: _shimmerCtrl, width: 140, height: 18, borderRadius: 4),
          const SizedBox(height: 8),
          _ShimmerBox(controller: _shimmerCtrl, width: double.infinity, height: 13, borderRadius: 4),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 12),
          ...List.generate(3, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                _ShimmerBox(controller: _shimmerCtrl, width: 38, height: 38, borderRadius: 8),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ShimmerBox(controller: _shimmerCtrl, width: 60, height: 11, borderRadius: 4),
                      const SizedBox(height: 4),
                      _ShimmerBox(controller: _shimmerCtrl, width: 100, height: 13, borderRadius: 4),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final AnimationController controller;
  final double width;
  final double height;
  final double borderRadius;
  final BoxShape shape;

  const _ShimmerBox({
    required this.controller,
    required this.width,
    required this.height,
    this.borderRadius = 4,
    this.shape = BoxShape.rectangle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: shape,
            borderRadius: shape == BoxShape.circle ? null : BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + (2.0 * controller.value), 0.0),
              end: Alignment(1.0 + (2.0 * controller.value), 0.0),
              colors: [
                Colors.grey.shade200.withValues(alpha: 0.5),
                Colors.grey.shade200,
                Colors.grey.shade200.withValues(alpha: 0.5),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

class _AgeTheme {
  final Color primary;
  final Color secondary;
  final Color background;
  final Color cardBg;
  final List<Color> gradient;
  final IconData icon;

  const _AgeTheme({
    required this.primary,
    required this.secondary,
    required this.background,
    required this.cardBg,
    required this.gradient,
    required this.icon,
  });
}