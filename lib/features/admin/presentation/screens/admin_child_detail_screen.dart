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

class _AdminChildDetailScreenState extends ConsumerState<AdminChildDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _isLoading = true;
  String? _childName;
  String? _childGender;
  int? _ageMonths;

  List<Map<String, dynamic>> _growthRecords = [];
  List<Map<String, dynamic>> _kpspRecords = [];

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

  Widget _buildGrowthTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileCard(),
          const SizedBox(height: 20),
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

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: Colors.white24,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white30, width: 1.5),
            ),
            child: ClipOval(
              child: AvatarUtils.childAvatar(
                ageMonths: _ageMonths ?? 0,
                width: 52,
                height: 52,
                placeholder: Icon(_childGender == 'L' ? Icons.child_care_rounded : Icons.child_friendly_rounded, color: Colors.white, size: 28),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_childName ?? '-', style: AppTypography.headlineSmall.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text(
                  '${_ageMonths ?? 0} bulan  •  ${_childGender == 'L' ? 'Laki-laki' : 'Perempuan'}',
                  style: AppTypography.bodySmall.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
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