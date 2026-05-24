import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class AgeSpecificMpasiScreen extends StatefulWidget {
  final int ageMonths;
  final DateTime? birthDate;
  const AgeSpecificMpasiScreen({super.key, required this.ageMonths, this.birthDate});

  @override
  State<AgeSpecificMpasiScreen> createState() => _AgeSpecificMpasiScreenState();
}

class _AgeSpecificMpasiScreenState extends State<AgeSpecificMpasiScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final jsonString = await rootBundle.loadString('assets/mpasi_gizi_kia2024.json');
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

  Map<String, dynamic>? _getPanduanByAge() {
    if (_data == null) return null;
    final list = _data!['panduan_mpasi'] as List? ?? [];
    for (final item in list) {
      final minAge = item['usia_bulan_min'] as int? ?? 0;
      final maxAge = item['usia_bulan_max'] as int? ?? 0;
      if (_effectiveAgeMonths >= minAge && _effectiveAgeMonths <= maxAge) {
        return item as Map<String, dynamic>;
      }
    }
    return null;
  }

  Color _getAgeColor() {
    if (_effectiveAgeMonths < 6) return const Color(0xFF00796B);
    if (_effectiveAgeMonths < 9) return const Color(0xFFD81B60);
    if (_effectiveAgeMonths < 12) return const Color(0xFFEF6C00);
    if (_effectiveAgeMonths < 24) return const Color(0xFF1565C0);
    return const Color(0xFF2E7D32);
  }

  Color _getAgeBg() {
    if (_effectiveAgeMonths < 6) return const Color(0xFFE0F2F1);
    if (_effectiveAgeMonths < 9) return const Color(0xFFFCE4EC);
    if (_effectiveAgeMonths < 12) return const Color(0xFFFFF3E0);
    if (_effectiveAgeMonths < 24) return const Color(0xFFE3F2FD);
    return const Color(0xFFF1F8E9);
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
    final color = _getAgeColor();
    final bg = _getAgeBg();
    final ageKey = _getGroupLabel();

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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderChip(color, ageKey),
                  const SizedBox(height: 12),
                  _buildYouTubeCtaCard(color, bg),
                  if (_isAsiOnly())
                    _buildAsiCard(color)
                  else
                    _buildContent(color, bg),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderChip(Color color, String ageKey) {
    return Container(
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
          Text('Usia $ageKey', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _buildAsiCard(Color color) {
    final panduan = _getPanduanByAge();
    final asiData = panduan?['asi'] as Map<String, dynamic>?;
    final catatan = (asiData?['catatan_menyusui'] as List?)?.cast<String>() ?? [];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Icon(Icons.water_drop_rounded, size: 56, color: color.withValues(alpha: 0.4)),
          const SizedBox(height: 14),
          Text('ASI Eksklusif', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–5 bulan cukup\nmendapat ASI eksklusif tanpa\nmakanan tambahan apapun.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF888888), height: 1.5),
          ),
          if (catatan.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            ...catatan.take(5).map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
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

  Widget _buildContent(Color color, Color bg) {
    final panduan = _getPanduanByAge();
    final mpasiData = panduan?['mpasi'] as Map<String, dynamic>?;
    final resepList = (mpasiData?['resep_terverifikasi'] as List?) ?? [];
    final contohMenu = (mpasiData?['contoh_menu_terverifikasi'] as List?) ?? [];
    final prinsip = (mpasiData?['prinsip_mpasi'] as List?)?.cast<String>() ?? [];
    final makananDihindari = (panduan?['makanan_dihindari'] as List?)?.cast<String>() ?? [];
    final suplemenWajib = (mpasiData?['suplemen_wajib'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final sumber = panduan?['sumber'] as String? ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (resepList.isNotEmpty && widget.ageMonths < 12) ...[
          _buildResepSection(color, bg, resepList, mpasiData),
          const SizedBox(height: 20),
        ],
        if (contohMenu.isNotEmpty && widget.ageMonths >= 12 && widget.ageMonths < 24) ...[
          _buildContohMenuSection(color, bg, contohMenu),
          const SizedBox(height: 20),
        ],
        if (prinsip.isNotEmpty) ...[
          _buildPrinsipSection(color, prinsip),
          const SizedBox(height: 20),
        ],
        if (makananDihindari.isNotEmpty) ...[
          _buildMakananDihindariSection(color, bg, makananDihindari),
          const SizedBox(height: 20),
        ],
        if (suplemenWajib.isNotEmpty) ...[
          _buildSuplemenSection(color, bg, suplemenWajib),
          const SizedBox(height: 20),
        ],
        if (mpasiData != null) ...[
          _buildCaraMembuatSection(color, mpasiData),
          const SizedBox(height: 20),
        ],
        if (sumber.isNotEmpty) ...[
          _buildSumberSection(color, sumber),
        ],
      ],
    );
  }

  Widget _buildPrinsipSection(Color color, List<String> prinsip) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.checklist_rounded, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Text('Prinsip MPASI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: prinsip.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p, style: const TextStyle(fontSize: 12, color: Color(0xFF666666), height: 1.4))),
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

  Widget _buildResepSection(Color color, Color bg, List<dynamic> resepList, Map<String, dynamic>? mpasiData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Resep Terverifikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 12),
        ...resepList.map((resep) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _ResepCard(
            resep: resep as Map<String, dynamic>,
            color: color,
            bg: bg,
            mpasiData: mpasiData,
          ),
        )),
      ],
    );
  }

  Widget _buildContohMenuSection(Color color, Color bg, List<dynamic> contohMenu) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Contoh Menu Keluarga', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: contohMenu.asMap().entries.map((entry) {
              final index = entry.key;
              final menu = entry.value as String;
              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                        child: Center(child: Text('${index + 1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(menu, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1A0A12)))),
                      Icon(Icons.restaurant_rounded, color: color.withValues(alpha: 0.5), size: 18),
                    ],
                  ),
                  if (index < contohMenu.length - 1) const Divider(height: 20),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMakananDihindariSection(Color color, Color bg, List<String> makananDihindari) {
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
            children: makananDihindari.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item, style: const TextStyle(fontSize: 13, color: Color(0xFF444444), height: 1.4))),
                    ],
                  ),
                  if (index < makananDihindari.length - 1) const SizedBox(height: 8),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSuplemenSection(Color color, Color bg, List<Map<String, dynamic>> suplemen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.medication_rounded, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Text('Suplemen Wajib', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 12),
        ...suplemen.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.2)),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s['nama'] as String? ?? '', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
                const SizedBox(height: 8),
                if (s['dosis'] != null)
                  _buildSuplemenRow(Icons.medical_services_rounded, 'Dosis', s['dosis'] as String?),
                if (s['frekuensi'] != null)
                  _buildSuplemenRow(Icons.repeat_rounded, 'Frekuensi', s['frekuensi'] as String?),
                if (s['jadwal'] != null)
                  _buildSuplemenRow(Icons.calendar_today_rounded, 'Jadwal', s['jadwal'] as String?),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildSuplemenRow(IconData icon, String label, String? value) {
    if (value == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: const Color(0xFF888888)),
          const SizedBox(width: 6),
          Text('$label: ', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A0A12))),
        ],
      ),
    );
  }

  Widget _buildCaraMembuatSection(Color color, Map<String, dynamic> mpasiData) {
    final dariKeluarga = mpasiData['cara_membuat_dari_makanan_keluarga'] as Map<String, dynamic>?;
    final dariMentah = mpasiData['cara_membuat_dari_bahan_mentah'] as Map<String, dynamic>?;

    if (dariKeluarga == null && dariMentah == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.kitchen_rounded, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Text('Cara Membuat MPASI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 12),
        if (dariKeluarga != null) ...[
          _buildCaraCard(color, 'Dari Makanan Keluarga', Icons.home_rounded, dariKeluarga),
          const SizedBox(height: 12),
        ],
        if (dariMentah != null)
          _buildCaraCard(color, 'Dari Bahan Mentah', Icons.kitchen_rounded, dariMentah),
      ],
    );
  }

  Widget _buildCaraCard(Color color, String title, IconData icon, Map<String, dynamic> data) {
    final bahan = (data['bahan'] as List?)?.cast<String>() ?? [];
    final cara = (data['cara'] as List?)?.cast<String>() ?? [];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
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
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          if (bahan.isNotEmpty) ...[
            Text('Bahan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(height: 6),
            ...bahan.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: color.withValues(alpha: 0.5), shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b, style: const TextStyle(fontSize: 12, color: Color(0xFF666666)))),
                ],
              ),
            )),
            const SizedBox(height: 12),
          ],
          if (cara.isNotEmpty) ...[
            Text('Cara:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(height: 6),
            ...cara.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Center(child: Text('${e.key + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color))),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.value, style: const TextStyle(fontSize: 12, color: Color(0xFF666666), height: 1.4))),
                ],
              ),
            )),
          ],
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
                      'Tutorial Video MPASI',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tonton video tutorial pembuatan MPASI sehat di YouTube resmi.',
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

class _ResepCard extends StatefulWidget {
  final Map<String, dynamic> resep;
  final Color color;
  final Color bg;
  final Map<String, dynamic>? mpasiData;

  const _ResepCard({
    required this.resep,
    required this.color,
    required this.bg,
    this.mpasiData,
  });

  @override
  State<_ResepCard> createState() => _ResepCardState();
}

class _ResepCardState extends State<_ResepCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final nama = widget.resep['nama'] as String? ?? 'Resep';
    final usia = widget.resep['usia'] as String? ?? '';
    final jumlahPorsi = widget.resep['jumlah_porsi'] as int? ?? 0;
    final bahan = (widget.resep['bahan'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final caraMembuat = (widget.resep['cara_membuat'] as List?)?.cast<String>() ?? [];
    final buahPendamping = widget.resep['buah_pendamping'];
    final selingan = (widget.mpasiData?['makanan_selingan'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.color.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 4))],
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
                      decoration: BoxDecoration(color: widget.bg, borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.soup_kitchen_rounded, color: widget.color, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: widget.bg, borderRadius: BorderRadius.circular(100)),
                            child: Text(usia, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: widget.color)),
                          ),
                          const SizedBox(height: 6),
                          Text(nama, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A0A12))),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: widget.color, size: 28),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildChip(Icons.restaurant_rounded, '$jumlahPorsi porsi'),
                    const SizedBox(width: 8),
                    _buildChip(Icons.bar_chart_rounded, 'Mudah'),
                  ],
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
                  _buildBahanSection(bahan),
                  if (buahPendamping != null) ...[
                    const SizedBox(height: 12),
                    _buildBuahSection(buahPendamping is Map ? buahPendamping as Map<String, dynamic> : null),
                  ],
                  if (selingan.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildSelinganSection(selingan),
                  ],
                  const SizedBox(height: 12),
                  _buildLangkahSection(caraMembuat),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: widget.color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: widget.color)),
        ],
      ),
    );
  }

  Widget _buildBahanSection(List<Map<String, dynamic>> bahan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bahan:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.color)),
        const SizedBox(height: 8),
        ...bahan.map((b) {
          final nama = b['nama'] as String? ?? '';
          final berat = b['berat_g'];
          final ukuran = b['ukuran_rumah'] as String?;

          String displayText = nama;
          if (berat != null) displayText += ' $berat g';
          if (ukuran != null && ukuran.isNotEmpty) displayText += ' ($ukuran)';

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: widget.color.withValues(alpha: 0.5), shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: Text(displayText, style: const TextStyle(fontSize: 13, color: Color(0xFF444444), height: 1.4))),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBuahSection(Map<String, dynamic>? buah) {
    if (buah == null) return const SizedBox.shrink();

    final nama = buah['nama'] as String? ?? '';
    final berat = buah['berat_g'];
    final ukuran = buah['ukuran_rumah'] as String?;

    String displayText = nama;
    if (berat != null) displayText += ' $berat g';
    if (ukuran != null && ukuran.isNotEmpty) displayText += ' ($ukuran)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Buah Pendamping:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.color)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: widget.bg, borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, size: 14, color: widget.color),
              const SizedBox(width: 6),
              Flexible(child: Text(displayText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: widget.color))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSelinganSection(List<Map<String, dynamic>> selingan) {
    if (selingan.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Makanan Selingan:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.color)),
        const SizedBox(height: 8),
        ...selingan.map((s) {
          final nama = s['nama'] as String? ?? '';
          final bahan = (s['bahan'] as List?)?.cast<Map<String, dynamic>>() ?? [];

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.bg.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nama, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: widget.color)),
                if (bahan.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: bahan.map((b) {
                      final namaB = b['nama'] as String? ?? '';
                      final berat = b['berat_g'];
                      return Text(
                        berat != null ? '$namaB ($berat g)' : namaB,
                        style: TextStyle(fontSize: 11, color: widget.color.withValues(alpha: 0.7)),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLangkahSection(List<String> caraMembuat) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Langkah Membuat:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.color)),
        const SizedBox(height: 10),
        ...caraMembuat.asMap().entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: widget.bg, shape: BoxShape.circle),
                  child: Center(child: Text('${e.key + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: widget.color))),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(e.value, style: const TextStyle(fontSize: 13, color: Color(0xFF444444), height: 1.4))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}