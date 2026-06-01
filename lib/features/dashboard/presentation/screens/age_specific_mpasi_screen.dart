import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../core/utils/mpasi_data_engine.dart';

class AgeSpecificMpasiScreen extends StatefulWidget {
  final int ageMonths;
  final DateTime? birthDate;
  const AgeSpecificMpasiScreen({super.key, required this.ageMonths, this.birthDate});

  @override
  State<AgeSpecificMpasiScreen> createState() => _AgeSpecificMpasiScreenState();
}

class _AgeSpecificMpasiScreenState extends State<AgeSpecificMpasiScreen> with TickerProviderStateMixin {
  Map<String, dynamic>? _data;
  Map<String, dynamic> _resepData = {};
  bool _loading = true;
  late AnimationController _shimmerCtrl;

  static const List<_AgeTheme> _recipeThemes = [
    _AgeTheme(
      primary: Color(0xFFD81B60), // Deep Pink
      secondary: Color(0xFFEC407A),
      background: Color(0xFFFFF5F8),
      cardBg: Color(0xFFFCE4EC),
      gradient: [Color(0xFFD81B60), Color(0xFFEC407A)],
      icon: Icons.restaurant_rounded,
    ),
    _AgeTheme(
      primary: Color(0xFF00796B), // Teal
      secondary: Color(0xFF00ACC1),
      background: Color(0xFFF2F9F9),
      cardBg: Color(0xFFE0F2F1),
      gradient: [Color(0xFF00796B), Color(0xFF00ACC1)],
      icon: Icons.restaurant_rounded,
    ),
    _AgeTheme(
      primary: Color(0xFFEF6C00), // Orange
      secondary: Color(0xFFFF9800),
      background: Color(0xFFFFFBF5),
      cardBg: Color(0xFFFFF3E0),
      gradient: [Color(0xFFEF6C00), Color(0xFFFF9800)],
      icon: Icons.restaurant_rounded,
    ),
    _AgeTheme(
      primary: Color(0xFF2E7D32), // Green
      secondary: Color(0xFF66BB6A),
      background: Color(0xFFF5FBF6),
      cardBg: Color(0xFFF1F8E9),
      gradient: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
      icon: Icons.restaurant_rounded,
    ),
    _AgeTheme(
      primary: Color(0xFF1565C0), // Blue
      secondary: Color(0xFF42A5F5),
      background: Color(0xFFF5F9FD),
      cardBg: Color(0xFFE3F2FD),
      gradient: [Color(0xFF1565C0), Color(0xFF42A5F5)],
      icon: Icons.restaurant_rounded,
    ),
    _AgeTheme(
      primary: Color(0xFF6A1B9A), // Purple
      secondary: Color(0xFFBA68C8),
      background: Color(0xFFFAF5FC),
      cardBg: Color(0xFFEDE7F6),
      gradient: [Color(0xFF6A1B9A), Color(0xFFBA68C8)],
      icon: Icons.restaurant_rounded,
    ),
  ];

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
    try {
      if (!MpasiDataEngine.instance.isInitialized) {
        await MpasiDataEngine.instance.initialize();
      }

      setState(() {
        _data = MpasiDataEngine.instance.rawData.isNotEmpty
            ? MpasiDataEngine.instance.rawData
            : null;
        _resepData = MpasiDataEngine.instance.resepData;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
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

  String _getAgeDescription() {
    final age = _effectiveAgeMonths;
    if (age < 6) return 'Fase ASI Eksklusif untuk mendukung kekebalan tubuh alami si kecil.';
    if (age < 9) return 'Fase pengenalan MPASI awal dengan tekstur halus dan saring (puree/bubur).';
    if (age < 12) return 'Fase eksplorasi rasa dan tekstur cincang halus atau finger food lembut.';
    if (age < 24) return 'Fase peralihan ke makanan keluarga dengan gizi seimbang dan tekstur lunak.';
    return 'Fase pemantapan nutrisi harian anak dengan menu keluarga seimbang.';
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
          'Panduan Resep MPASI',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? _buildLoadingSkeleton()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderCard(theme),
                  const SizedBox(height: 16),
                  _buildYouTubeCtaCard(theme),
                  if (_isAsiOnly())
                    _buildAsiCard(theme)
                  else
                    _buildContent(theme),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard(_AgeTheme theme) {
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
                      _getAgeDescription(),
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
    final panduan = _getPanduanByAge();
    final asiData = panduan?['asi'] as Map<String, dynamic>?;
    final catatan = (asiData?['catatan_menyusui'] as List?)?.cast<String>() ?? [];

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
            child: Icon(Icons.water_drop_rounded, size: 48, color: theme.primary),
          ),
          const SizedBox(height: 14),
          Text(
            'ASI Eksklusif',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: theme.primary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bayi usia 0–5 bulan cukup mendapat ASI eksklusif tanpa makanan tambahan apapun.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.5),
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
                      style: const TextStyle(fontSize: 12, color: Color(0xFF555555), height: 1.4),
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

  Widget _buildContent(_AgeTheme theme) {
    final panduan = _getPanduanByAge();
    final mpasiData = panduan?['mpasi'] as Map<String, dynamic>?;
    final age = _effectiveAgeMonths;
    List<dynamic> resepList = [];
    if (_resepData.isNotEmpty && age >= 6) {
      String key = '';
      if (age >= 6 && age <= 8) {
        key = 'mpasi_6_8_bulan';
      } else if (age >= 9 && age <= 11) {
        key = 'mpasi_9_11_bulan';
      } else if (age >= 12 && age <= 23) {
        key = 'mpasi_12_23_bulan';
      } else if (age >= 24) {
        key = 'usia_2_5_tahun';
      }

      if (key.isNotEmpty) {
        resepList = _resepData['resep']?[key]?['daftar_resep'] as List? ?? [];
      }
    }
    if (resepList.isEmpty) {
      resepList = (mpasiData?['resep_terverifikasi'] as List?) ?? [];
    }
    final contohMenu = (mpasiData?['contoh_menu_terverifikasi'] as List?) ?? [];
    final prinsip = (mpasiData?['prinsip_mpasi'] as List?)?.cast<String>() ?? [];
    final makananDihindari = (panduan?['makanan_dihindari'] as List?)?.cast<String>() ?? [];
    final suplemenWajib = (mpasiData?['suplemen_wajib'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    final sumber = () {
      String footerSumber = panduan?['sumber'] as String? ?? '';
      if (_resepData.isNotEmpty && age >= 6) {
        String key = '';
        if (age >= 6 && age <= 8) {
          key = 'mpasi_6_8_bulan';
        } else if (age >= 9 && age <= 11) {
          key = 'mpasi_9_11_bulan';
        } else if (age >= 12 && age <= 23) {
          key = 'mpasi_12_23_bulan';
        } else if (age >= 24) {
          key = 'usia_2_5_tahun';
        }
        if (key.isNotEmpty) {
          final resepSumber = _resepData['resep']?[key]?['sumber'] as String?;
          if (resepSumber != null && resepSumber.isNotEmpty) {
            if (footerSumber.isNotEmpty) {
              footerSumber += ' & $resepSumber';
            } else {
              footerSumber = resepSumber;
            }
          }
        }
      }
      return footerSumber;
    }();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (resepList.isNotEmpty) ...[
          _buildResepSection(theme, resepList, mpasiData),
          const SizedBox(height: 20),
        ],
        if (contohMenu.isNotEmpty && widget.ageMonths >= 12 && widget.ageMonths < 24) ...[
          _buildContohMenuSection(theme, contohMenu),
          const SizedBox(height: 20),
        ],
        if (prinsip.isNotEmpty) ...[
          _buildPrinsipSection(theme, prinsip),
          const SizedBox(height: 20),
        ],
        if (makananDihindari.isNotEmpty) ...[
          _buildMakananDihindariSection(theme, makananDihindari),
          const SizedBox(height: 20),
        ],
        if (suplemenWajib.isNotEmpty) ...[
          _buildSuplemenSection(theme, suplemenWajib),
          const SizedBox(height: 20),
        ],
        if (mpasiData != null) ...[
          _buildCaraMembuatSection(theme, mpasiData),
          const SizedBox(height: 20),
        ],
        if (sumber.isNotEmpty) ...[
          _buildSumberSection(theme.primary, sumber),
        ],
      ],
    );
  }

  Widget _buildPrinsipSection(_AgeTheme _, List<String> prinsip) {
    const theme = _AgeTheme(
      primary: Color(0xFF2E7D32), // Green
      secondary: Color(0xFF4CAF50),
      background: Color(0xFFF1F8E9),
      cardBg: Color(0xFFF5FBF6),
      gradient: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
      icon: Icons.checklist_rounded,
    );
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
              child: Icon(Icons.checklist_rounded, color: theme.primary, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'Prinsip MPASI',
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
            children: prinsip.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(color: theme.secondary, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p,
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

  Widget _buildResepSection(_AgeTheme theme, List<dynamic> resepList, Map<String, dynamic>? mpasiData) {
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
              child: Icon(Icons.receipt_long_rounded, color: theme.primary, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'Resep Terverifikasi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...resepList.asMap().entries.map((entry) {
          final index = entry.key;
          final resep = entry.value;
          final recipeTheme = _recipeThemes[index % _recipeThemes.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _ResepCard(
              resep: resep as Map<String, dynamic>,
              theme: recipeTheme,
              mpasiData: mpasiData,
            ),
          );
        }),
      ],
    );
  }

  Widget _buildContohMenuSection(_AgeTheme _, List<dynamic> contohMenu) {
    const theme = _AgeTheme(
      primary: Color(0xFF5E35B1), // Purple
      secondary: Color(0xFF7E57C2),
      background: Color(0xFFF8F5FC),
      cardBg: Color(0xFFEDE7F6),
      gradient: [Color(0xFF5E35B1), Color(0xFF7E57C2)],
      icon: Icons.restaurant_rounded,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contoh Menu Keluarga',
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
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: theme.gradient),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          menu,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A0A12)),
                        ),
                      ),
                      Icon(Icons.restaurant_rounded, color: theme.primary.withValues(alpha: 0.5), size: 18),
                    ],
                  ),
                  if (index < contohMenu.length - 1)
                    Divider(height: 20, color: theme.primary.withValues(alpha: 0.08)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMakananDihindariSection(_AgeTheme theme, List<String> makananDihindari) {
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
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF553333), height: 1.4),
                        ),
                      ),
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

  Widget _buildSuplemenSection(_AgeTheme _, List<Map<String, dynamic>> suplemen) {
    const theme = _AgeTheme(
      primary: Color(0xFF00796B), // Teal
      secondary: Color(0xFF00ACC1),
      background: Color(0xFFF2F9F9),
      cardBg: Color(0xFFE0F2F1),
      gradient: [Color(0xFF00796B), Color(0xFF00ACC1)],
      icon: Icons.medication_rounded,
    );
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
              child: Icon(Icons.medication_rounded, color: theme.primary, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'Suplemen Wajib',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...suplemen.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.primary.withValues(alpha: 0.15), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: theme.primary.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s['nama'] as String? ?? '',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: theme.primary),
                ),
                const SizedBox(height: 8),
                if (s['dosis'] != null)
                  _buildSuplemenRow(theme, Icons.medical_services_rounded, 'Dosis', s['dosis'] as String?),
                if (s['frekuensi'] != null)
                  _buildSuplemenRow(theme, Icons.repeat_rounded, 'Frekuensi', s['frekuensi'] as String?),
                if (s['jadwal'] != null)
                  _buildSuplemenRow(theme, Icons.calendar_today_rounded, 'Jadwal', s['jadwal'] as String?),
              ],
            ),
          ),
        )),
      ],
    );
  }

  Widget _buildSuplemenRow(_AgeTheme theme, IconData icon, String label, String? value) {
    if (value == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: theme.primary.withValues(alpha: 0.6)),
          const SizedBox(width: 6),
          Text('$label: ', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A0A12))),
        ],
      ),
    );
  }

  Widget _buildCaraMembuatSection(_AgeTheme _, Map<String, dynamic> mpasiData) {
    final dariKeluarga = mpasiData['cara_membuat_dari_makanan_keluarga'] as Map<String, dynamic>?;
    final dariMentah = mpasiData['cara_membuat_dari_bahan_mentah'] as Map<String, dynamic>?;

    if (dariKeluarga == null && dariMentah == null) return const SizedBox.shrink();

    const theme = _AgeTheme(
      primary: Color(0xFFEF6C00), // Orange/Amber
      secondary: Color(0xFFFF9800),
      background: Color(0xFFFFFBF5),
      cardBg: Color(0xFFFFF3E0),
      gradient: [Color(0xFFEF6C00), Color(0xFFFF9800)],
      icon: Icons.kitchen_rounded,
    );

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
              child: Icon(Icons.kitchen_rounded, color: theme.primary, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'Cara Membuat MPASI',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: theme.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (dariKeluarga != null) ...[
          _buildCaraCard(theme, 'Dari Makanan Keluarga', Icons.home_rounded, dariKeluarga),
          const SizedBox(height: 12),
        ],
        if (dariMentah != null)
          _buildCaraCard(theme, 'Dari Bahan Mentah', Icons.kitchen_rounded, dariMentah),
      ],
    );
  }

  Widget _buildCaraCard(_AgeTheme theme, String title, IconData icon, Map<String, dynamic> data) {
    final bahan = (data['bahan'] as List?)?.cast<String>() ?? [];
    final cara = (data['cara'] as List?)?.cast<String>() ?? [];

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: theme.gradient),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 16),
              ),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: theme.primary)),
            ],
          ),
          const SizedBox(height: 12),
          if (bahan.isNotEmpty) ...[
            Text('Bahan:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: theme.primary)),
            const SizedBox(height: 6),
            ...bahan.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(top: 6),
                    decoration: BoxDecoration(color: theme.secondary, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(b, style: const TextStyle(fontSize: 12.5, color: Color(0xFF555555)))),
                ],
              ),
            )),
            const SizedBox(height: 12),
          ],
          if (cara.isNotEmpty) ...[
            Text('Cara:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: theme.primary)),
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
                      gradient: LinearGradient(colors: theme.gradient),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${e.key + 1}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(e.value, style: const TextStyle(fontSize: 12.5, color: Color(0xFF555555), height: 1.45))),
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
    final theme = _getAgeTheme();
    final isAsi = _isAsiOnly();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: double.infinity,
            height: 96,
            borderRadius: 24,
          ),
          const SizedBox(height: 16),

          if (isAsi) ...[
            // ASI Card
            _buildAsiCardSkeleton(theme.primary),
          ] else ...[
            // YouTube Card Cta
            _ShimmerBox(
              controller: _shimmerCtrl,
              width: double.infinity,
              height: 80,
              borderRadius: 16,
            ),
            const SizedBox(height: 20),

            // Resep Terverifikasi Header
            Row(
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 28,
                  height: 28,
                  borderRadius: 8,
                ),
                const SizedBox(width: 10),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 150,
                  height: 18,
                  borderRadius: 4,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Recipe Cards Skeletons (2 cards)
            _buildResepCardSkeleton(theme.primary),
            const SizedBox(height: 14),
            _buildResepCardSkeleton(theme.primary),
            const SizedBox(height: 20),

            // Prinsip MPASI Header & List
            _buildPrinsipSkeleton(theme.primary),
          ],
        ],
      ),
    );
  }

  Widget _buildResepCardSkeleton(Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.12), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Row(
        children: [
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 48,
            height: 48,
            borderRadius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 80,
                  height: 18,
                  borderRadius: 100,
                ),
                const SizedBox(height: 8),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 180,
                  height: 16,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 24,
            height: 24,
            borderRadius: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildAsiCardSkeleton(Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: Colors.grey.shade200,
          ),
          const SizedBox(height: 12),
          ...List.generate(5, (i) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 6,
                  height: 6,
                  borderRadius: 4,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ShimmerBox(
                    controller: _shimmerCtrl,
                    width: double.infinity,
                    height: 12,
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

  Widget _buildPrinsipSkeleton(Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _ShimmerBox(
              controller: _shimmerCtrl,
              width: 28,
              height: 28,
              borderRadius: 8,
            ),
            const SizedBox(width: 10),
            _ShimmerBox(
              controller: _shimmerCtrl,
              width: 120,
              height: 16,
              borderRadius: 4,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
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
          padding: const EdgeInsets.all(16),
          child: Column(
            children: List.generate(4, (i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ShimmerBox(
                    controller: _shimmerCtrl,
                    width: 8,
                    height: 8,
                    borderRadius: 4,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: double.infinity,
                      height: 12,
                      borderRadius: 4,
                    ),
                  ),
                ],
              ),
            )),
          ),
        ),
      ],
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

class _ResepCard extends StatefulWidget {
  final Map<String, dynamic> resep;
  final _AgeTheme theme;
  final Map<String, dynamic>? mpasiData;

  const _ResepCard({
    required this.resep,
    required this.theme,
    this.mpasiData,
  });

  @override
  State<_ResepCard> createState() => _ResepCardState();
}

class _ResepCardState extends State<_ResepCard> {
  bool _expanded = false;

  /// Safe cast: handle kasus struktur data tidak sesuai (mis. Map seharusnya List)
  List<Map<String, dynamic>> _safeCastListOfMap(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  List<String> _safeCastListOfString(dynamic raw) {
    if (raw is List) {
      return raw.whereType<String>().toList();
    }
    return <String>[];
  }

  Map<String, dynamic>? _safeCastMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final nama = widget.resep['nama'] as String? ?? 'Resep';
    final usia = widget.resep['usia'] as String? ?? '';
    final jumlahPorsi = widget.resep['jumlah_porsi'] as int? ?? 0;
    final bahan = _safeCastListOfMap(widget.resep['bahan']);
    final caraMembuat = _safeCastListOfString(widget.resep['cara_membuat']);
    final buahPendamping = widget.resep['buah_pendamping'];
    final selingan = _safeCastListOfMap(widget.mpasiData?['makanan_selingan']);
    final nilaiGizi = _safeCastMap(widget.resep['nilai_gizi_per_porsi']);
    final halaman = widget.resep['halaman'];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.theme.primary.withValues(alpha: 0.12), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: widget.theme.primary.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gambar resep
                  if (widget.resep['image_path'] != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        widget.resep['image_path'] as String,
                        height: 130,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 130,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                widget.theme.primary.withValues(alpha: 0.15),
                                widget.theme.secondary.withValues(alpha: 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Icon(
                              Icons.soup_kitchen_rounded,
                              color: widget.theme.primary.withValues(alpha: 0.3),
                              size: 48,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.theme.primary.withValues(alpha: 0.15),
                              widget.theme.secondary.withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.soup_kitchen_rounded, color: widget.theme.primary, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    widget.theme.primary.withValues(alpha: 0.15),
                                    widget.theme.secondary.withValues(alpha: 0.1),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: Text(
                                usia,
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: widget.theme.primary),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              nama,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF1A0A12)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: widget.theme.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: widget.theme.primary, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildChip(Icons.restaurant_rounded, '$jumlahPorsi porsi'),
                      _buildChip(Icons.bar_chart_rounded, 'Mudah'),
                      if (halaman != null)
                        _buildChip(Icons.menu_book_rounded, 'Hal. $halaman'),
                      if (nilaiGizi != null) ...[
                        _buildChip(Icons.bolt_rounded, '${nilaiGizi['energi_kkal']} kkal'),
                        _buildChip(Icons.egg_alt_rounded, '${nilaiGizi['protein_g']}g P'),
                        _buildChip(Icons.opacity_rounded, '${nilaiGizi['lemak_g']}g L'),
                      ],
                    ],
                  ),
                ],
              ),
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
        color: widget.theme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: widget.theme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: widget.theme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildBahanSection(List<Map<String, dynamic>> bahan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bahan:',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.theme.primary),
        ),
        const SizedBox(height: 8),
        ...bahan.map((b) {
          final nama = b['nama'] as String? ?? '';
          final berat = b['bullet_g'] ?? b['berat_g'];
          final ukuran = b['ukuran_rumah'] as String?;

          String displayText = nama;
          if (berat != null) displayText += ' $berat g';
          if (ukuran != null && ukuran.isNotEmpty) displayText += ' ($ukuran)';

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: widget.theme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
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
        Text(
          'Buah Pendamping:',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.theme.primary),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: widget.theme.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.eco_rounded, size: 14, color: widget.theme.primary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  displayText,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: widget.theme.primary),
                ),
              ),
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
        Text(
          'Makanan Selingan:',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.theme.primary),
        ),
        const SizedBox(height: 8),
        ...selingan.map((s) {
          final nama = s['nama'] as String? ?? '';
          final bahan = (s['bahan'] as List?)?.cast<Map<String, dynamic>>() ?? [];

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.theme.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.theme.primary.withValues(alpha: 0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: widget.theme.primary),
                ),
                if (bahan.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: bahan.map((b) {
                      final namaB = b['nama'] as String? ?? '';
                      final berat = b['berat_g'];
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: widget.theme.primary.withValues(alpha: 0.1)),
                        ),
                        child: Text(
                          berat != null ? '$namaB ($berat g)' : namaB,
                          style: TextStyle(fontSize: 11, color: widget.theme.primary, fontWeight: FontWeight.w500),
                        ),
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
        Text(
          'Langkah Membuat:',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: widget.theme.primary),
        ),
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
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: widget.theme.gradient,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${e.key + 1}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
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


