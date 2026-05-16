import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/firebase/firestore_schema.dart';
import '../../../../core/utils/avatar_utils.dart';

class AdminChildDetailScreen extends ConsumerStatefulWidget {
  final String childId;
  final String parentUid;

  const AdminChildDetailScreen({
    super.key,
    required this.childId,
    required this.parentUid,
  });

  @override
  ConsumerState<AdminChildDetailScreen> createState() =>
      _AdminChildDetailScreenState();
}

// Helper class for vaccine information
class _VaccineInfo {
  final String name;
  final List<int> doses;
  final String disease;
  final IconData icon;
  final Color color;
  const _VaccineInfo(this.name, this.doses, this.disease, this.icon, this.color);
}

class _AdminChildDetailScreenState extends ConsumerState<AdminChildDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _isLoading = true;
  String? _childName;
  String? _childGender;
  int? _ageMonths;
  String? _city;

  List<Map<String, dynamic>> _growthRecords = [];
  List<Map<String, dynamic>> _kpspRecords = [];

  // Vaccine definitions based on IDAI 2023 schedule
  static final List<_VaccineInfo> _vaccines = [
    _VaccineInfo('HepB', [0, 1, 6], 'Hepatitis B', Icons.vaccines_rounded, const Color(0xFFFFB74D)),
    _VaccineInfo('BCG', [1], 'Tuberkulosis', Icons.security_rounded, const Color(0xFF4FC3F7)),
    _VaccineInfo('Polio', [1, 2, 3, 4], 'Polio', Icons.local_pharmacy_rounded, const Color(0xFF9575CD)),
    _VaccineInfo('DPT-HB-Hib', [2, 3, 4, 18], 'Difteria, Pertusis, Tetanus, Hepatitis B, Hib', Icons.medical_services_rounded, const Color(0xFFE57373)),
    _VaccineInfo('PCV', [2, 3, 4, 15], 'Pneumonia, Otitis Media', Icons.air_rounded, const Color(0xFF81C784)),
    _VaccineInfo('Rotavirus', [2, 3, 4], 'Diare Rotavirus', Icons.water_drop_rounded, const Color(0xFFFFD54F)),
    _VaccineInfo('MR', [9, 18], 'Campak, Rubella', Icons.thermostat_rounded, const Color(0xFFFF8A65)),
    _VaccineInfo('Varicella', [12], 'Cacar Air', Icons.bubble_chart_rounded, const Color(0xFFFFD54F)),
    _VaccineInfo('Tifoid', [24], 'Demam Tifoid', Icons.thermostat_auto_rounded, const Color(0xFF4DB6AC)),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final db = FirebaseFirestore.instance;
    final base = db
        .collection(FirestoreSchema.users)
        .doc(widget.parentUid)
        .collection(FirestoreSchema.children)
        .doc(widget.childId);

    try {
      final childDoc = await base.get();
      if (!childDoc.exists) {
        if (mounted && context.mounted) {
          try { context.pop(); } catch (_) {}
        }
        return;
      }

      final d = childDoc.data()!;
      final bd = d[FirestoreSchema.fBirthDate] as Timestamp?;
      final now = DateTime.now();
      final age = bd != null
          ? (now.year - bd.toDate().year) * 12 + (now.month - bd.toDate().month)
          : 0;

      final results = await Future.wait([
        base.collection(FirestoreSchema.growthRecords)
            .orderBy(FirestoreSchema.fMeasuredAt, descending: true)
            .get(),
        base.collection(FirestoreSchema.kpspResults)
            .orderBy(FirestoreSchema.fEvaluatedAt, descending: true)
            .get(),
      ]);

      if (!mounted) return;

      _growthRecords = results[0].docs.map((doc) {
        final data = doc.data();
        return {
          'date': data[FirestoreSchema.fMeasuredAt],
          'weight': data[FirestoreSchema.fWeightKg],
          'height': data[FirestoreSchema.fHeightCm],
          'headCircumference': data[FirestoreSchema.fHeadCircCm],
          'nutritionalStatus': data[FirestoreSchema.fNutritionalStatus],
          'weightForAge': data[FirestoreSchema.fZscoreWfa]?.toString(),
          'weightForHeight': data[FirestoreSchema.fZscoreWfl]?.toString(),
          'heightForAge': data[FirestoreSchema.fZscoreLhfa]?.toString(),
        };
      }).toList();

      _kpspRecords = results[1].docs.map((doc) {
        final data = doc.data();
        return {
          'date': data[FirestoreSchema.fEvaluatedAt],
          'score': data[FirestoreSchema.fScore],
          'interpretation': data[FirestoreSchema.fInterpretation],
        };
      }).toList();

      setState(() {
        _childName = d[FirestoreSchema.fName] as String? ?? '-';
        _childGender = d[FirestoreSchema.fGender] as String? ?? 'L';
        _city = d[FirestoreSchema.fCity] as String?;
        _ageMonths = age;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data: $e')),
        );
      }
    }
  }

  String _formatDate(dynamic date) {
    if (date is Timestamp) return DateFormat('dd MMM yyyy').format(date.toDate());
    if (date is String) {
      final d = DateTime.tryParse(date);
      if (d != null) return DateFormat('dd MMM yyyy').format(d);
    }
    return '-';
  }

  String _nutritionLabel(String? s) => switch (s) {
    'good' => 'Gizi Baik',
    'under' => 'Gizi Kurang',
    'severe' => 'Gizi Buruk',
    'over' => 'Gizi Lebih',
    _ => 'Belum Diukur',
  };

  Color _nutritionColor(String? s) => switch (s) {
    'good' => AppColors.success,
    'under' => AppColors.warning,
    'severe' => AppColors.primaryDark,
    'over' => const Color(0xFFE11D48),
    _ => AppColors.textHint,
  };

  Color _nutritionBg(String? s) => switch (s) {
    'good' => const Color(0xFFECFDF5),
    'under' => const Color(0xFFFFFBEB),
    'severe' => const Color(0xFFFEF2F2),
    'over' => const Color(0xFFFFF1F2),
    _ => const Color(0xFFF3F4F6),
  };

  String _kpspLabel(String? i) => switch (i) {
    'S' => 'Sesuai',
    'M' => 'Meragukan',
    'P' => 'Penyimpangan',
    _ => '-',
  };

  Color _kpspColor(String? i) => switch (i) {
    'S' => AppColors.success,
    'M' => AppColors.warning,
    'P' => AppColors.error,
    _ => AppColors.textHint,
  };

  Color _kpspBg(String? i) => switch (i) {
    'S' => const Color(0xFFECFDF5),
    'M' => const Color(0xFFFFFBEB),
    'P' => const Color(0xFFFEF2F2),
    _ => const Color(0xFFF3F4F6),
  };

  // Determine vaccine dose status
  Color _getDoseColor(int doseAge, int currentAge) {
    if (currentAge >= doseAge) {
      return AppColors.success; // Done
    } else if (currentAge >= doseAge - 1) {
      return const Color(0xFFF59E0B); // Soon (<1 month)
    }
    return AppColors.textHint; // Not yet
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.primary),
          onPressed: () {
            try { context.pop(); } catch (_) { context.go(Routes.adminDashboard); }
          },
        ),
        title: Text(
          _childName ?? 'Detail Anak',
          style: AppTypography.headlineMedium.copyWith(color: AppColors.primary),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textHint,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Riwayat Pertumbuhan'),
            Tab(text: 'Riwayat KPSP'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabCtrl,
              children: [_buildGrowthTab(), _buildKpspTab()],
            ),
    );
  }

  Widget _buildProfileCard() {
    final latestRecord = _growthRecords.isNotEmpty ? _growthRecords.first : null;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF8B1A4A), Color(0xFFD4246E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circle - top right
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Decorative circle - bottom left
          Positioned(
            bottom: -30,
            left: -30,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar and name row
                Row(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: AvatarUtils.childAvatar(
                          ageMonths: _ageMonths ?? 0,
                          width: 72,
                          height: 72,
                          placeholder: Icon(
                            _childGender == 'L' ? Icons.child_care_rounded : Icons.child_friendly_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _childName ?? '-',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildInfoPill(Icons.cake_rounded, '${_ageMonths ?? 0} bulan'),
                              const SizedBox(width: 8),
                              _buildInfoPill(
                                _childGender == 'L' ? Icons.male_rounded : Icons.female_rounded,
                                _childGender == 'L' ? 'Laki-laki' : 'Perempuan',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Stats row (Berat & Tinggi dari database)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatItem(
                          'Berat',
                          latestRecord?['weight'] != null ? '${latestRecord!['weight']} kg' : '-',
                          Icons.monitor_weight_outlined,
                        ),
                      ),
                      Container(width: 1, height: 40, color: Colors.white24),
                      Expanded(
                        child: _buildStatItem(
                          'Tinggi',
                          latestRecord?['height'] != null ? '${latestRecord!['height']} cm' : '-',
                          Icons.height_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Badges row
                Row(
                  children: [
                    if (latestRecord?['nutritionalStatus'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.restaurant_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              _nutritionLabel(latestRecord!['nutritionalStatus'] as String?),
                              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    if (latestRecord?['nutritionalStatus'] != null) const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            _city ?? 'Lokasi tidak diketahui',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildImmunizationCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF16A34A), Color(0xFF22C55E)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.vaccines_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status Imunisasi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Jadwal IDAI 2023',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Legend
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendDot(AppColors.success, 'Sudah'),
                const SizedBox(width: 16),
                _buildLegendDot(const Color(0xFFF59E0B), 'Segera (<1 bulan)'),
                const SizedBox(width: 16),
                _buildLegendDot(AppColors.textHint, 'Belum'),
              ],
            ),
          ),
          const Divider(),
          // Vaccine list
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: _vaccines.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final vaccine = _vaccines[index];
              return _buildVaccineRow(vaccine);
            },
          ),
          // Note
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '* Jadwal berdasarkan usia anak saat ini',
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textHint,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.labelSmall,
        ),
      ],
    );
  }

  Widget _buildVaccineRow(_VaccineInfo vaccine) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: vaccine.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(vaccine.icon, color: vaccine.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vaccine.name,
                  style: AppTypography.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  vaccine.disease,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: vaccine.doses.map((doseAge) {
              final color = _getDoseColor(doseAge, _ageMonths ?? 0);
              return Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: color, width: 1.5),
                  ),
                  child: Icon(
                    color == AppColors.success ? Icons.check : Icons.circle,
                    size: 12,
                    color: color,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileCard(),
          const SizedBox(height: 20),
          _buildImmunizationCard(),
          const SizedBox(height: 24),
          Text('Riwayat Pertumbuhan', style: AppTypography.headlineSmall),
          const SizedBox(height: 12),
          if (_growthRecords.isEmpty)
            _buildEmptyState('Belum ada data pengukuran.', Icons.straighten_rounded)
          else
            ...List.generate(_growthRecords.length, (i) {
              final r = _growthRecords[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatDate(r['date']), style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _nutritionBg(r['nutritionalStatus'] as String?),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _nutritionLabel(r['nutritionalStatus'] as String?),
                            style: AppTypography.labelSmall.copyWith(
                              color: _nutritionColor(r['nutritionalStatus'] as String?),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildMetricChip(Icons.monitor_weight_outlined, 'Berat', r['weight'] != null ? '${r['weight']} kg' : '-'),
                        const SizedBox(width: 10),
                        _buildMetricChip(Icons.height_rounded, 'Tinggi', r['height'] != null ? '${r['height']} cm' : '-'),
                        const SizedBox(width: 10),
                        _buildMetricChip(Icons.circle_outlined, 'LK', r['headCircumference'] != null ? '${r['headCircumference']} cm' : '-'),
                      ],
                    ),
                    const Divider(height: 20),
                    _buildZScoreRow('BB/U', r['weightForAge'] as String?),
                    _buildZScoreRow('TB/U', r['heightForAge'] as String?),
                    _buildZScoreRow('BB/TB', r['weightForHeight'] as String?),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildMetricChip(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFFF8F9FC), borderRadius: BorderRadius.circular(10)),
        child: Column(
          children: [
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
            Text(value, style: AppTypography.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _buildZScoreRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text('$label:', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Text(value ?? '-', style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildKpspTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileCard(),
          const SizedBox(height: 20),
          Text('Riwayat KPSP', style: AppTypography.headlineSmall),
          const SizedBox(height: 12),
          if (_kpspRecords.isEmpty)
            _buildEmptyState('Belum ada data KPSP.', Icons.psychology_outlined)
          else
            ...List.generate(_kpspRecords.length, (i) {
              final r = _kpspRecords[i];
              final interp = r['interpretation'] as String? ?? '';
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(color: _kpspBg(interp), shape: BoxShape.circle),
                      child: Center(child: Text('${r['score'] ?? '-'}', style: AppTypography.headlineSmall.copyWith(color: _kpspColor(interp), fontWeight: FontWeight.w800))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_formatDate(r['date']), style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                          const SizedBox(height: 4),
                          Text('Skor: ${r['score'] ?? '-'} dari 10', style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: _kpspBg(interp), borderRadius: BorderRadius.circular(12)),
                            child: Text(_kpspLabel(interp), style: AppTypography.labelSmall.copyWith(color: _kpspColor(interp), fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 48, color: AppColors.textHint.withValues(alpha: 0.5)),
            const SizedBox(height: 8),
            Text(msg, style: AppTypography.bodyMedium.copyWith(color: AppColors.textHint)),
          ],
        ),
      ),
    );
  }
}
