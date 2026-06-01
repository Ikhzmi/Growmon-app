import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../core/utils/mpasi_data_engine.dart';
import '../../../../shared/widgets/app_bottom_nav.dart';

class MpasiGuideScreen extends StatefulWidget {
  const MpasiGuideScreen({super.key});

  @override
  State<MpasiGuideScreen> createState() => _MpasiGuideScreenState();
}

class _MpasiGuideScreenState extends State<MpasiGuideScreen> with TickerProviderStateMixin {
  int _selectedGroup = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _panduanMpasi = [];
  Map<String, dynamic> _resepData = {};
  late AnimationController _shimmerCtrl;

  static const _ageTeal = Color(0xFF00796B);
  static const _ageTealBg = Color(0xFFE0F2F1);
  static const _agePink = Color(0xFFD81B60);
  static const _agePinkBg = Color(0xFFFCE4EC);
  static const _ageOrange = Color(0xFFEF6C00);
  static const _ageOrangeBg = Color(0xFFFFF3E0);
  static const _ageBlue = Color(0xFF1565C0);
  static const _ageBlueBg = Color(0xFFE3F2FD);

  static const _ageGroupColors = [
    (_ageTeal, _ageTealBg),
    (_agePink, _agePinkBg),
    (_ageOrange, _ageOrangeBg),
    (_ageBlue, _ageBlueBg),
  ];

  static const _ageGroupLabels = [
    '0–6 Bulan',
    '6–8 Bulan',
    '9–11 Bulan',
    '12–23 Bulan',
  ];

  static const _ageGroupFullLabels = [
    '0–6 Bulan',
    '6–8 Bulan',
    '9–11 Bulan',
    '12–23 Bulan',
  ];

  static const _ageGroupIcons = [
    Icons.water_drop_rounded,
    Icons.blender_rounded,
    Icons.restaurant_rounded,
    Icons.child_care_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _loadMpasiData();
  }

  @override
  void dispose() {
    _shimmerCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMpasiData() async {
    try {
      if (!MpasiDataEngine.instance.isInitialized) {
        await MpasiDataEngine.instance.initialize();
      }

      if (!mounted) return;
      setState(() {
        _panduanMpasi = MpasiDataEngine.instance.panduanMpasi;
        _resepData = MpasiDataEngine.instance.resepData;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  int _getAvatarAgeForGroup(int group) {
    switch (group) {
      case 1: return 7;
      case 2: return 10;
      case 3: return 18;
      default: return 0;
    }
  }

  Map<String, dynamic>? _getMpasiData(int index) {
    if (index < _panduanMpasi.length) {
      return _panduanMpasi[index];
    }
    return null;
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
    switch (_selectedGroup) {
      case 0:
        return 'menu makan sehat bayi 0-6 bulan asi eksklusif';
      case 1:
        return 'resep mpasi 6-8 bulan homemade padat gizi';
      case 2:
        return 'resep mpasi 9-11 bulan padat gizi lengkap';
      case 3:
        return 'menu keluarga 12-23 bulan recipes sehat';
      default:
        return 'menu makan sehat keluarga食谱';
    }
  }

  Widget _buildYouTubeCtaCard(Color color, Color bg) {
    if (_selectedGroup == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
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
                    Text(
                      'Tonton di YouTube',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Panduan video MPASI untuk usia ${_ageGroupLabels[_selectedGroup]}',
                      style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.open_in_new_rounded, color: Colors.white.withValues(alpha: 0.8), size: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = _ageGroupColors[_selectedGroup];
    final color = colors.$1;
    final bg = colors.$2;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Panduan Resep MPASI',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? _buildLoadingSkeleton()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _ageGroupLabels.length,
                      itemBuilder: (ctx, i) {
                        final isSelected = i == _selectedGroup;
                        final c = _ageGroupColors[i].$1;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedGroup = i),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: isSelected ? c : Colors.white,
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(
                                color: isSelected ? c : const Color(0xFFE0E0E0),
                              ),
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
                  _buildContent(color, bg),
                ],
              ),
            ),
      bottomNavigationBar: const AppBottomNav(activeTab: BottomNavTab.mpasi),
    );
  }

  Widget _buildContent(Color color, Color bg) {
    final mpasiData = _getMpasiData(_selectedGroup);
    final icon = _ageGroupIcons[_selectedGroup];
    final fullLabel = _ageGroupFullLabels[_selectedGroup];

    if (_selectedGroup == 0) {
      return Column(
        key: ValueKey(_selectedGroup),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoBanner(
            icon: icon,
            fullLabel: fullLabel,
            ringkasan: 'Berikan HANYA ASI saja tanpa tambahan apapun hingga usia 6 bulan.',
            color: color,
            bg: bg,
          ),
          const SizedBox(height: 16),
          _buildAsiOnlyCard(color, bg),
          const SizedBox(height: 16),
          _buildPrinsipSection([
            'Tepat waktu: mulai usia 6 bulan',
            'Adekuat: jumlah, frekuensi, tekstur, variasi memadai',
            'Aman: bersih, cuci tangan sebelum siapkan',
            'Benar: berikan secara teratur',
          ], color, bg),
          const SizedBox(height: 16),
          _buildSourceFooter(mpasiData?['sumber'] ?? 'Buku KIA 2024, hal. 38-39'),
        ],
      );
    }



    final ringkasan = mpasiData?['ringkasan'] ?? '';
    final mpasi = mpasiData?['mpasi'] as Map<String, dynamic>?;
    List<dynamic> resepList = [];
    if (_resepData.isNotEmpty && _selectedGroup > 0) {
      String key = '';
      if (_selectedGroup == 1) {
        key = 'mpasi_6_8_bulan';
      }
      if (_selectedGroup == 2) {
        key = 'mpasi_9_11_bulan';
      }
      if (_selectedGroup == 3) {
        key = 'mpasi_12_23_bulan';
      }
      if (key.isNotEmpty) {
        resepList = _resepData['resep']?[key]?['daftar_resep'] as List? ?? [];
      }
    }
    if (resepList.isEmpty) {
      resepList = mpasi?['resep_terverifikasi'] as List? ?? [];
    }
    final prinsipList = mpasi?['prinsip_mpasi'] as List? ?? [];
    final makananDihindari = mpasiData?['makanan_dihindari'] as List? ?? [];
    final suplemenWajib = mpasiData?['suplemen_wajib'] as List<dynamic>? ?? [];
    final dariKeluarga = mpasi?['cara_membuat_dari_makanan_keluarga'] as Map<String, dynamic>?;
    final dariMentah = mpasi?['cara_membuat_dari_bahan_mentah'] as Map<String, dynamic>?;

    return Column(
      key: ValueKey(_selectedGroup),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoBanner(
          icon: icon,
          fullLabel: fullLabel,
          ringkasan: ringkasan,
          color: color,
          bg: bg,
        ),
        const SizedBox(height: 16),

        _buildYouTubeCtaCard(color, bg),
        const SizedBox(height: 16),

        if (resepList.isNotEmpty) ...[
          Text(
            'Resep MPASI Terverifikasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
            const SizedBox(height: 12),
            ...resepList.map((resep) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildResepCard(resep, color, bg),
                )),
            const SizedBox(height: 8),
          ],

          if (prinsipList.isNotEmpty) ...[
            _buildPrinsipSection(prinsipList.cast<String>(), color, bg),
            const SizedBox(height: 16),
          ],

          if (makananDihindari.isNotEmpty) ...[
            _buildMakananDihindariSection(makananDihindari.cast<String>(), color, bg),
            const SizedBox(height: 16),
          ],

          if (_selectedGroup == 3 && suplemenWajib.isNotEmpty) ...[
            _buildSuplemenSection(suplemenWajib.cast<Map<String, dynamic>>(), color, bg),
            const SizedBox(height: 16),
          ],

          if (dariKeluarga != null || dariMentah != null) ...[
            _buildCaraMembuatSection(dariKeluarga, dariMentah, color, bg),
            const SizedBox(height: 16),
          ],

          _buildSourceFooter(() {
            String footerSumber = mpasiData?['sumber'] ?? 'Buku KIA 2024';
            if (_resepData.isNotEmpty && _selectedGroup > 0) {
              String key = '';
              if (_selectedGroup == 1) {
                key = 'mpasi_6_8_bulan';
              }
              if (_selectedGroup == 2) {
                key = 'mpasi_9_11_bulan';
              }
              if (_selectedGroup == 3) {
                key = 'mpasi_12_23_bulan';
              }
              if (key.isNotEmpty) {
                final resepSumber = _resepData['resep']?[key]?['sumber'] as String?;
                if (resepSumber != null && resepSumber.isNotEmpty) {
                  footerSumber += ' & $resepSumber';
                }
              }
            }
            return footerSumber;
          }()),
        ],
      );
  }

  Widget _buildInfoBanner({
    required IconData icon,
    required String fullLabel,
    required String ringkasan,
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
              border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
            ),
            child: ClipOval(
              child: AvatarUtils.childAvatar(
                ageMonths: _getAvatarAgeForGroup(_selectedGroup),
                width: 44,
                height: 44,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Usia $fullLabel',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  ringkasan,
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
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Icon(Icons.water_drop_rounded, size: 56, color: color.withValues(alpha: 0.4)),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–6 bulan cukup\nmendapat ASI eksklusif tanpa\nmakanan tambahan apapun.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildPrinsipSection(List<String> prinsip, Color color, Color bg) {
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
              Icon(Icons.lightbulb_outline_rounded, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                'Prinsip MPASI',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...prinsip.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${e.key + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: color,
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
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 20),
              const SizedBox(width: 8),
              Text(
                'Makanan yang Dihindari',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFD32F2F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: makanan.map((item) => Container(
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
                )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSuplemenSection(List<Map<String, dynamic>> suplemen, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBDEFB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.medication_rounded, color: Color(0xFF1976D2), size: 20),
              const SizedBox(width: 8),
              Text(
                'Suplemen Wajib',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1976D2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...suplemen.map((s) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE3F2FD)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.medical_services_rounded,
                          color: Color(0xFF1976D2), size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s['nama'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A0A12),
                            ),
                          ),
                          if (s['dosis'] != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Dosis: ${s['dosis']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                          if (s['frekuensi'] != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Frekuensi: ${s['frekuensi']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                          if (s['jadwal'] != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Jadwal: ${s['jadwal']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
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

  Widget _buildCaraMembuatSection(Map<String, dynamic>? dariKeluarga, Map<String, dynamic>? dariMentah, Color color, Color bg) {
    if (dariKeluarga == null && dariMentah == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.restaurant_menu_rounded, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              'Cara Membuat MPASI',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (dariKeluarga != null) ...[
          _buildCaraCard(color, bg, 'Dari Makanan Keluarga (Matang)', Icons.home_rounded, dariKeluarga),
          const SizedBox(height: 12),
        ],
        if (dariMentah != null)
          _buildCaraCard(color, bg, 'Dari Bahan Mentah', Icons.kitchen_rounded, dariMentah),
      ],
    );
  }

  Widget _buildCaraCard(Color color, Color bg, String title, IconData icon, Map<String, dynamic> data) {
    final bahan = (data['bahan'] as List?) ?? [];
    final cara = (data['cara'] as List?) ?? [];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (bahan.isNotEmpty) ...[
            Text(
              'Bahan:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            ...bahan.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.only(top: 6),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          b.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF666666),
                          ),
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
          ],
          if (cara.isNotEmpty) ...[
            Text(
              'Cara:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            ...cara.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '${e.key + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.value.toString(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF666666),
                            height: 1.4,
                          ),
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

  Widget _buildResepCard(Map<String, dynamic> resep, Color color, Color bg) {
    return _MpasiResepCardWidget(
      resep: resep,
      color: color,
      bg: bg,
    );
  }

  Widget _buildSourceFooter(String sumber) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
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

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tab chips
          SizedBox(
            height: 44,
            child: Row(
              children: List.generate(4, (i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 80,
                  height: 44,
                  borderRadius: 100,
                ),
              )),
            ),
          ),
          const SizedBox(height: 20),
          // Info banner
          _buildInfoBannerSkeleton(),
          const SizedBox(height: 16),
          if (_selectedGroup == 0) ...[
            // ASI card (for 0-6 month)
            _buildAsiCardSkeleton(),
            const SizedBox(height: 16),
            // Prinsip section
            _buildPrinsipSkeleton(),
            const SizedBox(height: 16),
          ] else ...[
            // YouTube Card Skeleton
            _buildYouTubeCardSkeleton(),
            const SizedBox(height: 16),
            // Recipe List Skeletons
            _buildRecipeCardSkeleton(),
            const SizedBox(height: 12),
            _buildRecipeCardSkeleton(),
            const SizedBox(height: 16),
            // Content Card Skeleton
            _buildContentCardSkeleton(),
            const SizedBox(height: 16),
          ],
          // Source footer
          _buildSourceFooterSkeleton(),
        ],
      ),
    );
  }

  Widget _buildInfoBannerSkeleton() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 44,
            height: 44,
            borderRadius: 100,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 100,
                  height: 14,
                  borderRadius: 4,
                ),
                const SizedBox(height: 6),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: double.infinity,
                  height: 12,
                  borderRadius: 4,
                ),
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
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 56,
            height: 56,
            borderRadius: 100,
          ),
          const SizedBox(height: 14),
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 120,
            height: 18,
            borderRadius: 4,
          ),
          const SizedBox(height: 8),
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 200,
            height: 13,
            borderRadius: 4,
          ),
          const SizedBox(height: 4),
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 180,
            height: 13,
            borderRadius: 4,
          ),
          const SizedBox(height: 4),
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 160,
            height: 13,
            borderRadius: 4,
          ),
        ],
      ),
    );
  }

  Widget _buildPrinsipSkeleton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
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
              _ShimmerBox(
                controller: _shimmerCtrl,
                width: 20,
                height: 20,
                borderRadius: 4,
              ),
              const SizedBox(width: 8),
              _ShimmerBox(
                controller: _shimmerCtrl,
                width: 100,
                height: 15,
                borderRadius: 4,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(4, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 24,
                  height: 24,
                  borderRadius: 100,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ShimmerBox(
                    controller: _shimmerCtrl,
                    width: double.infinity,
                    height: 13,
                    borderRadius: 4,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSourceFooterSkeleton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: _ShimmerBox(
          controller: _shimmerCtrl,
          width: 180,
          height: 11,
          borderRadius: 4,
        ),
      ),
    );
  }

  Widget _buildYouTubeCardSkeleton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFB71C1C),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 48,
            height: 48,
            borderRadius: 12,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 120,
                  height: 14,
                  borderRadius: 4,
                ),
                const SizedBox(height: 4),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 180,
                  height: 11,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeCardSkeleton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ShimmerBox(
                controller: _shimmerCtrl,
                width: 44,
                height: 44,
                borderRadius: 12,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 60,
                      height: 10,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 6),
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 140,
                      height: 15,
                      borderRadius: 4,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _ShimmerBox(controller: _shimmerCtrl, width: 50, height: 20, borderRadius: 20),
                        const SizedBox(width: 6),
                        _ShimmerBox(controller: _shimmerCtrl, width: 80, height: 20, borderRadius: 20),
                        const SizedBox(width: 6),
                        _ShimmerBox(controller: _shimmerCtrl, width: 60, height: 20, borderRadius: 20),
                      ],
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

  Widget _buildContentCardSkeleton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ShimmerBox(
                controller: _shimmerCtrl,
                width: 24,
                height: 24,
                borderRadius: 8,
              ),
              const SizedBox(width: 8),
              _ShimmerBox(
                controller: _shimmerCtrl,
                width: 100,
                height: 15,
                borderRadius: 4,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(4, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 24,
                  height: 24,
                  borderRadius: 100,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ShimmerBox(
                    controller: _shimmerCtrl,
                    width: double.infinity,
                    height: 13,
                    borderRadius: 4,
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

  const _ShimmerBox({
    required this.controller,
    required this.width,
    required this.height,
    this.borderRadius = 4,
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
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + (2.0 * controller.value), 0),
              end: Alignment(1.0 + (2.0 * controller.value), 0),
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

class _MpasiResepCardWidget extends StatefulWidget {
  final Map<String, dynamic> resep;
  final Color color;
  final Color bg;

  const _MpasiResepCardWidget({
    required this.resep,
    required this.color,
    required this.bg,
  });

  @override
  State<_MpasiResepCardWidget> createState() => _MpasiResepCardWidgetState();
}

class _MpasiResepCardWidgetState extends State<_MpasiResepCardWidget> {
  bool _expanded = false;

  Widget _buildNutrientBadge(String label, String value, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama = widget.resep['nama'] ?? '';
    final jumlahPorsi = widget.resep['jumlah_porsi'] ?? 0;
    final bahan = widget.resep['bahan'] as List? ?? [];
    final buahPendamping = widget.resep['buah_pendamping'];
    final caraMembuat = widget.resep['cara_membuat'] as List? ?? [];
    final nilaiGizi = widget.resep['nilai_gizi_per_porsi'] as Map<String, dynamic>?;
    final halaman = widget.resep['halaman'];

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: widget.color.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar resep
            if (widget.resep['image_path'] != null) ...[
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.asset(
                  widget.resep['image_path'] as String,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 140,
                    decoration: BoxDecoration(
                      color: widget.bg,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.restaurant_rounded,
                        color: widget.color.withValues(alpha: 0.3),
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: widget.bg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.restaurant_rounded,
                          color: widget.color,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: widget.bg,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '$jumlahPorsi porsi',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: widget.color,
                                    ),
                                  ),
                                ),
                                if (halaman != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF5F5F5),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Resep Makanan Lokal hal. $halaman',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              nama,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A0A12),
                              ),
                            ),
                            if (nilaiGizi != null) ...[
                              const SizedBox(height: 6),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _buildNutrientBadge('Energi', '${nilaiGizi['energi_kkal']} kkal', const Color(0xFFE65100), const Color(0xFFFFF3E0)),
                                    const SizedBox(width: 4),
                                    _buildNutrientBadge('Protein', '${nilaiGizi['protein_g']}g', const Color(0xFF2E7D32), const Color(0xFFE8F5E9)),
                                    const SizedBox(width: 4),
                                    _buildNutrientBadge('Lemak', '${nilaiGizi['lemak_g']}g', const Color(0xFF1565C0), const Color(0xFFE3F2FD)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        color: widget.color,
                        size: 28,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (_expanded) ...[
            const Divider(height: 1, color: Color(0xFFF0E0E8)),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bahan:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF444444),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...bahan.map((b) {
                    final namaBahan = b['nama'] ?? '';
                    final berat = b['berat_g'];
                    final ukuran = b['ukuran_rumah'] ?? '';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: widget.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              namaBahan,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF444444),
                              ),
                            ),
                          ),
                          if (berat != null)
                            Text(
                              '$berat g',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: widget.color,
                              ),
                            ),
                          if (ukuran.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            Text(
                              '($ukuran)',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF888888),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }),

                  if (buahPendamping != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFE082)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.apple_rounded,
                              color: Color(0xFFF57C00), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Buah Pendamping: ${_getValue(buahPendamping, 'nama') ?? ''} (${_getValue(buahPendamping, 'berat_g') ?? ''}g)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFE65100),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  const Text(
                    'Cara Membuat:',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF444444),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...caraMembuat.asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: widget.bg,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${e.key + 1}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: widget.color,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                e.value.toString(),
                                style: const TextStyle(
                                  fontSize: 12,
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
          ],
        ),
      ),
    );
  }

  dynamic _getValue(dynamic mapOrList, String key) {
    if (mapOrList is Map) {
      return mapOrList[key];
    }
    if (mapOrList is List && mapOrList.isNotEmpty && mapOrList.first is Map) {
      return (mapOrList.first as Map)[key];
    }
    return null;
  }
}