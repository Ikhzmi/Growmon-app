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

const _adminPrimary = Color(0xFF880E4F);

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

class _VaccineInfo {
  final String name;
  final List<int> doses;
  final String disease;
  final IconData icon;
  final Color color;
  final String? dbKey;
  const _VaccineInfo(this.name, this.doses, this.disease, this.icon, this.color, {this.dbKey});
}

class _AdminChildDetailScreenState extends ConsumerState<AdminChildDetailScreen>
    with TickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _isLoading = true;
  String? _childName;
  String? _childGender;
  int? _ageMonths;
  String? _city;

  bool get _isMale {
    final g = _childGender?.trim().toLowerCase() ?? 'l';
    return g == 'l' || g == 'laki-laki' || g == 'laki - laki' || g == 'male';
  }

  List<Map<String, dynamic>> _growthRecords = [];
  List<Map<String, dynamic>> _kpspRecords = [];
  List<String> _childImmunizations = [];
  late AnimationController _shimmerCtrl;

  static final List<_VaccineInfo> _vaccines = [
    _VaccineInfo('BCG', [1], 'Tuberkulosis', Icons.security_rounded, const Color(0xFF4FC3F7), dbKey: 'BCG'),
    _VaccineInfo('DPT 1', [2], 'Difteria, Pertusis, Tetanus', Icons.medical_services_rounded, const Color(0xFFE57373), dbKey: 'DPT 1'),
    _VaccineInfo('DPT 2', [3], 'Difteria, Pertusis, Tetanus', Icons.medical_services_rounded, const Color(0xFFE57373), dbKey: 'DPT 2'),
    _VaccineInfo('DPT 3', [4], 'Difteria, Pertusis, Tetanus', Icons.medical_services_rounded, const Color(0xFFE57373), dbKey: 'DPT 3'),
    _VaccineInfo('DPT 4', [18], 'Booster Difteria, Pertusis, Tetanus', Icons.medical_services_rounded, const Color(0xFFE57373), dbKey: 'DPT 4'),
    _VaccineInfo('Polio 1', [1], 'Polio', Icons.local_pharmacy_rounded, const Color(0xFF9575CD), dbKey: 'Polio 1'),
    _VaccineInfo('Polio 2', [2], 'Polio', Icons.local_pharmacy_rounded, const Color(0xFF9575CD), dbKey: 'Polio 2'),
    _VaccineInfo('Polio 3', [3], 'Polio', Icons.local_pharmacy_rounded, const Color(0xFF9575CD), dbKey: 'Polio 3'),
    _VaccineInfo('Campak', [9], 'Campak, Rubella', Icons.thermostat_rounded, const Color(0xFFFF8A65), dbKey: 'Campak'),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _shimmerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _shimmerCtrl.dispose();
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
            .get() as Future,
        base.collection(FirestoreSchema.kpspResults)
            .orderBy(FirestoreSchema.fEvaluatedAt, descending: true)
            .get() as Future,
        db.collection(FirestoreSchema.users).doc(widget.parentUid).get(),
      ]);

      if (!mounted) return;

      final growthSnap = results[0] as QuerySnapshot<Map<String, dynamic>>;
      final kpspSnap = results[1] as QuerySnapshot<Map<String, dynamic>>;
      final parentDoc = results[2] as DocumentSnapshot<Map<String, dynamic>>;

      _growthRecords = growthSnap.docs.map((doc) {
        final data = doc.data();
        final wfhZscore = data[FirestoreSchema.fZscoreWfl]?.toString();

        String? wfhStatus;
        if (wfhZscore != null) {
          final z = double.tryParse(wfhZscore);
          if (z != null) {
            if (z < -3) {
              wfhStatus = 'severelyWasted';
            } else if (z >= -3 && z < -2) {
              wfhStatus = 'wasted';
            } else if (z >= -2 && z <= 1) {
              wfhStatus = 'normal';
            } else if (z > 1 && z <= 2) {
              wfhStatus = 'possibleOverweight';
            } else if (z > 2 && z <= 3) {
              wfhStatus = 'overweight';
            } else if (z > 3) {
              wfhStatus = 'obese';
            }
          }
        }

        return {
          'date': data[FirestoreSchema.fMeasuredAt],
          'weight': data[FirestoreSchema.fWeightKg],
          'height': data[FirestoreSchema.fHeightCm],
          'headCircumference': data[FirestoreSchema.fHeadCircCm],
          'nutritionalStatus': data[FirestoreSchema.fNutritionalStatus],
          'weightForAge': data[FirestoreSchema.fZscoreWfa]?.toString(),
          'weightForHeight': wfhZscore,
          'weightForHeightStatus': wfhStatus,
          'heightForAge': data[FirestoreSchema.fZscoreLhfa]?.toString(),
          'ageMonths': data[FirestoreSchema.fAgeMonths],
        };
      }).toList();

      _kpspRecords = kpspSnap.docs.map((doc) {
        final data = doc.data();
        return {
          'date': data[FirestoreSchema.fEvaluatedAt],
          'score': data[FirestoreSchema.fScore],
          'interpretation': data[FirestoreSchema.fInterpretation],
        };
      }).toList();

      String? parentCity;
      if (parentDoc.exists) {
        final parentData = parentDoc.data();
        if (parentData != null) {
          parentCity = parentData[FirestoreSchema.fCity] as String?;
        }
      }

      setState(() {
        _childImmunizations = List<String>.from(d[FirestoreSchema.fImmunizations] ?? []);
        _childName = d[FirestoreSchema.fName] as String? ?? '-';
        _childGender = d[FirestoreSchema.fGender] as String? ?? 'L';
        _city = (d[FirestoreSchema.fCity] as String?) ?? parentCity;
        _ageMonths = age;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data. Silakan coba lagi.')),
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



  String _kpspLabel(String? i) => switch (i) {
    'appropriate' => 'Sesuai',
    'doubtful' => 'Meragukan',
    'deviation' => 'Penyimpangan',
    _ => '-',
  };

  bool _isImmunizationGiven(_VaccineInfo vaccine) {
    if (_childImmunizations.isEmpty) return false;
    final dbKey = vaccine.dbKey;
    if (dbKey == null) return false;
    return _childImmunizations.contains(dbKey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _adminPrimary),
          onPressed: () {
            try { context.pop(); } catch (_) { context.go(Routes.adminDashboard); }
          },
        ),
        title: Text(
          _childName ?? 'Detail Anak',
          style: AppTypography.headlineMedium.copyWith(color: _adminPrimary),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: _adminPrimary,
          unselectedLabelColor: AppColors.textHint,
          indicatorColor: _adminPrimary,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Riwayat Pertumbuhan'),
            Tab(text: 'Riwayat KPSP'),
          ],
        ),
      ),
      body: _isLoading
          ? _buildLoadingSkeleton()
          : TabBarView(
              controller: _tabCtrl,
              children: [_buildGrowthTab(), _buildKpspTab()],
            ),
    );
  }

  Widget _buildProfileCardSkeleton() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF880E4F), Color(0xFFE91E8C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _adminPrimary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 72,
                      height: 72,
                      shape: BoxShape.circle,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ShimmerBox(
                            controller: _shimmerCtrl,
                            width: 140,
                            height: 20,
                            borderRadius: 6,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _ShimmerBox(
                                controller: _shimmerCtrl,
                                width: 80,
                                height: 24,
                                borderRadius: 12,
                              ),
                              const SizedBox(width: 8),
                              _ShimmerBox(
                                controller: _shimmerCtrl,
                                width: 90,
                                height: 24,
                                borderRadius: 12,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _ShimmerBox(
                              controller: _shimmerCtrl,
                              width: 18,
                              height: 18,
                              borderRadius: 4,
                            ),
                            const SizedBox(height: 4),
                            _ShimmerBox(
                              controller: _shimmerCtrl,
                              width: 50,
                              height: 14,
                              borderRadius: 4,
                            ),
                            const SizedBox(height: 4),
                            _ShimmerBox(
                              controller: _shimmerCtrl,
                              width: 40,
                              height: 10,
                              borderRadius: 4,
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 40, color: Colors.white24),
                      Expanded(
                        child: Column(
                          children: [
                            _ShimmerBox(
                              controller: _shimmerCtrl,
                              width: 18,
                              height: 18,
                              borderRadius: 4,
                            ),
                            const SizedBox(height: 4),
                            _ShimmerBox(
                              controller: _shimmerCtrl,
                              width: 50,
                              height: 14,
                              borderRadius: 4,
                            ),
                            const SizedBox(height: 4),
                            _ShimmerBox(
                              controller: _shimmerCtrl,
                              width: 40,
                              height: 10,
                              borderRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 80,
                      height: 26,
                      borderRadius: 20,
                    ),
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 80,
                      height: 26,
                      borderRadius: 20,
                    ),
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 80,
                      height: 26,
                      borderRadius: 20,
                    ),
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 100,
                      height: 26,
                      borderRadius: 20,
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

  Widget _buildImmunizationCardSkeleton() {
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
                  child: _ShimmerBox(
                    controller: _shimmerCtrl,
                    width: 24,
                    height: 24,
                    borderRadius: 4,
                  ),
                ),
                const SizedBox(width: 12),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 120,
                  height: 18,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
          const Divider(),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: 9,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 40,
                      height: 40,
                      borderRadius: 10,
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
                            width: 60,
                            height: 12,
                            borderRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    _ShimmerBox(
                      controller: _shimmerCtrl,
                      width: 70,
                      height: 24,
                      borderRadius: 12,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecordSkeletonRow() {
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
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 80,
            height: 14,
            borderRadius: 4,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _ShimmerBox(
                        controller: _shimmerCtrl,
                        width: 18,
                        height: 18,
                        borderRadius: 4,
                      ),
                      const SizedBox(height: 4),
                      _ShimmerBox(
                        controller: _shimmerCtrl,
                        width: 40,
                        height: 10,
                        borderRadius: 4,
                      ),
                      const SizedBox(height: 4),
                      _ShimmerBox(
                        controller: _shimmerCtrl,
                        width: 50,
                        height: 12,
                        borderRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _ShimmerBox(
                        controller: _shimmerCtrl,
                        width: 18,
                        height: 18,
                        borderRadius: 4,
                      ),
                      const SizedBox(height: 4),
                      _ShimmerBox(
                        controller: _shimmerCtrl,
                        width: 40,
                        height: 10,
                        borderRadius: 4,
                      ),
                      const SizedBox(height: 4),
                      _ShimmerBox(
                        controller: _shimmerCtrl,
                        width: 50,
                        height: 12,
                        borderRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          _buildStatusRowSkeleton(),
          const SizedBox(height: 8),
          _buildStatusRowSkeleton(),
          const SizedBox(height: 8),
          _buildStatusRowSkeleton(),
        ],
      ),
    );
  }

  Widget _buildStatusRowSkeleton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 28,
            height: 28,
            borderRadius: 8,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 40,
                  height: 10,
                  borderRadius: 4,
                ),
                const SizedBox(height: 2),
                _ShimmerBox(
                  controller: _shimmerCtrl,
                  width: 100,
                  height: 13,
                  borderRadius: 4,
                ),
              ],
            ),
          ),
          _ShimmerBox(
            controller: _shimmerCtrl,
            width: 40,
            height: 22,
            borderRadius: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSectionSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ShimmerBox(
          controller: _shimmerCtrl,
          width: 180,
          height: 16,
          borderRadius: 4,
        ),
        const SizedBox(height: 12),
        _ShimmerBox(
          controller: _shimmerCtrl,
          width: double.infinity,
          height: 64,
          borderRadius: 16,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ShimmerBox(
                controller: _shimmerCtrl,
                width: double.infinity,
                height: 100,
                borderRadius: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ShimmerBox(
                controller: _shimmerCtrl,
                width: double.infinity,
                height: 100,
                borderRadius: 16,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileCardSkeleton(),
          const SizedBox(height: 20),
          _buildStatusSectionSkeleton(),
          const SizedBox(height: 20),
          _buildImmunizationCardSkeleton(),
          const SizedBox(height: 24),
          Text(
            'Riwayat Pertumbuhan',
            style: AppTypography.headlineSmall,
          ),
          const SizedBox(height: 12),
          ...List.generate(3, (i) => _buildRecordSkeletonRow()),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    final latestRecord = _growthRecords.isNotEmpty ? _growthRecords.first : null;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF880E4F), Color(0xFFE91E8C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _adminPrimary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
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
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                            _isMale ? Icons.child_care_rounded : Icons.child_friendly_rounded,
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
                                _isMale ? Icons.male_rounded : Icons.female_rounded,
                                _isMale ? 'Laki-laki' : 'Perempuan',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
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
                          (_ageMonths ?? 0) < 24 ? 'Panjang' : 'Tinggi',
                          latestRecord?['height'] != null ? '${latestRecord!['height']} cm' : '-',
                          Icons.straighten_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (latestRecord?['weightForAge'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.monitor_weight_outlined, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'BB/U',
                              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatZScore(latestRecord!['weightForAge'] as String),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    if (latestRecord?['heightForAge'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.straighten_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              (_ageMonths ?? 0) < 24 ? 'PB/U' : 'TB/U',
                              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatZScore(latestRecord!['heightForAge'] as String),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    if (latestRecord?['weightForHeight'] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.straighten_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              (_ageMonths ?? 0) < 24 ? 'BB/PB' : 'BB/TB',
                              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatZScore(latestRecord!['weightForHeight'] as String),
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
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
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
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
        ],
      ),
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
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _isImmunizationGiven(vaccine)
                      ? AppColors.success.withValues(alpha: 0.15)
                      : AppColors.textHint.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _isImmunizationGiven(vaccine)
                        ? AppColors.success
                        : AppColors.textHint,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    _isImmunizationGiven(vaccine) ? '✓' : '✗',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _isImmunizationGiven(vaccine)
                          ? AppColors.success
                          : AppColors.textHint,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _isImmunizationGiven(vaccine) ? 'Sudah' : 'Belum',
                style: AppTypography.labelSmall.copyWith(
                  color: _isImmunizationGiven(vaccine)
                      ? AppColors.success
                      : AppColors.textHint,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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
          if (_growthRecords.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildStatusSection(_growthRecords.first),
          ],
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
              final age = r['ageMonths'] as int? ?? _ageMonths ?? 0;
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
                    Text(_formatDate(r['date']), style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildMetricChip(Icons.monitor_weight_outlined, 'Berat', r['weight'] != null ? '${r['weight']} kg' : '-'),
                        const SizedBox(width: 10),
                        _buildMetricChip(Icons.straighten_rounded, age < 24 ? 'Panjang' : 'Tinggi', r['height'] != null ? '${r['height']} cm' : '-'),
                      ],
                    ),
                    const Divider(height: 20),
                    _buildStatusRow(
                      icon: Icons.monitor_weight_rounded,
                      label: 'BB/U',
                      value: _getWeightStatus(r['weightForAge'] as String?),
                      zscore: r['weightForAge'] as String?,
                      bgColor: _getWeightStatusBg(r['weightForAge'] as String?),
                      color: _getWeightStatusColor(r['weightForAge'] as String?),
                    ),
                    const SizedBox(height: 8),
                    _buildStatusRow(
                      icon: Icons.straighten_rounded,
                      label: age < 24 ? 'PB/U' : 'TB/U',
                      value: _getHeightStatus(r['heightForAge'] as String?),
                      zscore: r['heightForAge'] as String?,
                      bgColor: _getHeightStatusBg(r['heightForAge'] as String?),
                      color: _getHeightStatusColor(r['heightForAge'] as String?),
                    ),
                    const SizedBox(height: 8),
                    _buildStatusRow(
                      icon: Icons.straighten_rounded,
                      label: age < 24 ? 'BB/PB' : 'BB/TB',
                      value: _getWeightHeightStatus(r['weightForHeightStatus'] as String?),
                      zscore: r['weightForHeight'] as String?,
                      bgColor: _getWeightHeightBg(r['weightForHeight'] as String?),
                      color: _getWeightHeightColor(r['weightForHeight'] as String?),
                    ),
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
            Icon(icon, size: 18, color: _adminPrimary),
            const SizedBox(height: 4),
            Text(label, style: AppTypography.labelSmall.copyWith(color: AppColors.textHint)),
            Text(value, style: AppTypography.labelMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  String _formatZScore(String? val) {
    if (val == null) return '-';
    final d = double.tryParse(val);
    if (d == null) return val;
    return d.toStringAsFixed(2);
  }

  String _getWeightStatus(String? zscoreStr) {
    if (zscoreStr == null) return '-';
    final z = double.tryParse(zscoreStr);
    if (z == null) return '-';
    if (z < -3.0) return 'Berat badan sangat kurang (severely underweight)';
    if (z >= -3.0 && z < -2.0) return 'Berat badan kurang (underweight)';
    if (z >= -2.0 && z <= 1.0) return 'Berat badan normal';
    return 'Risiko berat badan lebih';
  }

  String _getHeightStatus(String? zscoreStr) {
    if (zscoreStr == null) return '-';
    final z = double.tryParse(zscoreStr);
    if (z == null) return '-';
    if (z < -3.0) return 'Sangat pendek (severely stunted)';
    if (z >= -3.0 && z < -2.0) return 'Pendek (stunted)';
    if (z >= -2.0 && z <= 3.0) return 'Normal';
    return 'Tinggi';
  }

  Color _getWeightHeightColor(String? zscoreStr) {
    if (zscoreStr == null) return AppColors.textHint;
    final z = double.tryParse(zscoreStr);
    if (z == null) return AppColors.textHint;
    if (z < -3.0) return AppColors.error; // Gizi buruk
    if (z >= -3.0 && z < -2.0) return AppColors.warning; // Gizi kurang
    if (z >= -2.0 && z <= 1.0) return AppColors.success; // Gizi baik
    if (z > 1.0 && z <= 2.0) return AppColors.warning; // Berisiko gizi lebih
    if (z > 2.0 && z <= 3.0) return AppColors.error; // Gizi lebih
    return AppColors.error; // Obesitas
  }

  Color _getWeightHeightBg(String? zscoreStr) {
    if (zscoreStr == null) return const Color(0xFFF3F4F6);
    final z = double.tryParse(zscoreStr);
    if (z == null) return const Color(0xFFF3F4F6);
    if (z < -3.0) return const Color(0xFFFFE4E6);
    if (z >= -3.0 && z < -2.0) return const Color(0xFFFFF3E0);
    if (z >= -2.0 && z <= 1.0) return const Color(0xFFECFDF5);
    if (z > 1.0 && z <= 2.0) return const Color(0xFFFFF3E0);
    if (z > 2.0 && z <= 3.0) return const Color(0xFFFFE4E6);
    return const Color(0xFFFFE4E6);
  }

  String _getWeightHeightStatus(String? status) {
    return switch (status) {
      'obese' => 'Obesitas (obese)',
      'overweight' => 'Gizi Lebih (overweight)',
      'possibleOverweight' => 'Berisiko Gizi Lebih',
      'normal' || 'good' => 'Gizi Baik (normal)',
      'wasted' || 'underweight' => 'Gizi Kurang (wasted)',
      'severelyWasted' || 'severe' => 'Gizi Buruk (severely wasted)',
      _ => status ?? '-',
    };
  }

  Color _getWeightStatusColor(String? zscoreStr) {
    if (zscoreStr == null) return AppColors.textHint;
    final z = double.tryParse(zscoreStr);
    if (z == null) return AppColors.textHint;
    if (z < -3.0) return AppColors.error;
    if (z >= -3.0 && z < -2.0) return AppColors.warning;
    if (z >= -2.0 && z <= 1.0) return AppColors.success;
    return AppColors.warning; // Risiko berat badan lebih
  }

  Color _getWeightStatusBg(String? zscoreStr) {
    if (zscoreStr == null) return const Color(0xFFF3F4F6);
    final z = double.tryParse(zscoreStr);
    if (z == null) return const Color(0xFFF3F4F6);
    if (z < -3.0) return const Color(0xFFFFE4E6);
    if (z >= -3.0 && z < -2.0) return const Color(0xFFFFF3E0);
    if (z >= -2.0 && z <= 1.0) return const Color(0xFFECFDF5);
    return const Color(0xFFFFF3E0); // Risiko berat badan lebih
  }

  Color _getHeightStatusColor(String? zscoreStr) {
    if (zscoreStr == null) return AppColors.textHint;
    final z = double.tryParse(zscoreStr);
    if (z == null) return AppColors.textHint;
    if (z < -3.0) return AppColors.error;
    if (z >= -3.0 && z < -2.0) return AppColors.warning;
    if (z >= -2.0 && z <= 3.0) return AppColors.success;
    return const Color(0xFF3B82F6); // Tinggi (Blue)
  }

  Color _getHeightStatusBg(String? zscoreStr) {
    if (zscoreStr == null) return const Color(0xFFF3F4F6);
    final z = double.tryParse(zscoreStr);
    if (z == null) return const Color(0xFFF3F4F6);
    if (z < -3.0) return const Color(0xFFFFE4E6);
    if (z >= -3.0 && z < -2.0) return const Color(0xFFFFF3E0);
    if (z >= -2.0 && z <= 3.0) return const Color(0xFFECFDF5);
    return const Color(0xFFEFF6FF); // Tinggi (Blue soft)
  }

  Widget _buildStatusRow({
    required IconData icon,
    required String label,
    required String value,
    required String? zscore,
    required Color bgColor,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.7),
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          if (zscore != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _formatZScore(zscore),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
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
              final score = r['score'] as int? ?? 0;
              return _buildKpspCard(r, interp, score, i);
            }),
          const SizedBox(height: 20),
          _buildKpspLegend(),
        ],
      ),
    );
  }

  Widget _buildKpspCard(Map<String, dynamic> r, String interp, int score, int index) {
    final colors = _getKpspColors(interp);
    final progress = score / 10;
    final label = _kpspLabel(interp);
    final icon = _getKpspIcon(interp);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 100),
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Transform.translate(
          offset: Offset(0, 15 * (1 - animValue)),
          child: Opacity(opacity: animValue.clamp(0.0, 1.0), child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.$1.withValues(alpha: 0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: colors.$1.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.$1, colors.$1.withValues(alpha: 0.85)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, color: Colors.white.withValues(alpha: 0.9), size: 14),
                            const SizedBox(width: 6),
                            Text(
                              _formatDate(r['date']),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.child_care_rounded, color: Colors.white.withValues(alpha: 0.8), size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'Usia ${_ageMonths ?? 0} bulan',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: colors.$1, size: 22),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: colors.$1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colors.$1, colors.$1.withValues(alpha: 0.7)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colors.$1.withValues(alpha: 0.4),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$score',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '/10',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Skor Perkembangan',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: progress),
                                duration: Duration(milliseconds: 600 + index * 100),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, _) {
                                  return LinearProgressIndicator(
                                    value: value,
                                    backgroundColor: colors.$1.withValues(alpha: 0.15),
                                    valueColor: AlwaysStoppedAnimation<Color>(colors.$1),
                                    minHeight: 12,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getKpspHint(interp),
                              style: AppTypography.labelSmall.copyWith(
                                color: colors.$1,
                                fontWeight: FontWeight.w600,
                              ),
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
      ),
    );
  }

  String _getKpspHint(String interp) {
    return switch (interp) {
      'appropriate' => 'Perkembangan baik',
      'doubtful' => 'Perlu stimulasi',
      'deviation' => 'Segera rujuk',
      _ => 'Tidak tersedia',
    };
  }

  (Color, Color) _getKpspColors(String interp) {
    return switch (interp) {
      'appropriate' => (const Color.fromARGB(255, 36, 135, 72), const Color(0xFFECFDF5)),
      'doubtful' => (const Color.fromARGB(255, 222, 168, 5), const Color(0xFFFFFBEB)),
      'deviation' => (const Color.fromARGB(255, 181, 29, 29), const Color(0xFFFEE2E2)),
      _ => (AppColors.textHint, const Color(0xFFF3F4F6)),
    };
  }

  IconData _getKpspIcon(String interp) {
    return switch (interp) {
      'appropriate' => Icons.check_circle_rounded,
      'doubtful' => Icons.help_rounded,
      'deviation' => Icons.warning_rounded,
      _ => Icons.help_outline_rounded,
    };
  }

  Widget _buildKpspLegend() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Keterangan Hasil KPSP',
            style: AppTypography.labelMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildLegendItem(const Color(0xFF22C55E), 'Sesuai', 'Skor 9-10'),
          _buildLegendItem(const Color(0xFFF59E0B), 'Meragukan', 'Skor 7-8'),
          _buildLegendItem(const Color(0xFFDC2626), 'Penyimpangan', 'Skor <6'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: AppTypography.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '- $subtitle',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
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

  Widget _buildStatusSection(Map<String, dynamic> latest) {
    final age = latest['ageMonths'] as int? ?? _ageMonths ?? 0;
    
    final bbZ = latest['weightForAge'] as String?;
    final tbZ = latest['heightForAge'] as String?;
    final bbtbStatus = latest['weightForHeightStatus'] as String?;
    final bbtbZ = latest['weightForHeight'] as String?;
    
    final wLabel = latest['weight'] != null ? '${latest['weight']} kg' : '- kg';
    final hLabel = latest['height'] != null ? '${latest['height']} cm' : '- cm';
    
    final bbStatusLabel = _getWeightStatusShort(bbZ);
    final tbStatusLabel = _getHeightStatusShort(tbZ);
    final bbtbStatusLabel = _getWeightHeightStatusShort(bbtbStatus);
    
    final bbCat = _getWeightCategory(bbZ);
    final tbCat = _getHeightCategory(tbZ);
    final bbtbCat = _getWeightHeightCategory(bbtbStatus);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Status Pertumbuhan Terbaru',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _buildAdminStatusCardWide(
          title: age < 24 ? 'STATUS GIZI (BB/PB)' : 'STATUS GIZI (BB/TB)',
          statusLabel: bbtbStatusLabel,
          zscore: bbtbZ,
          category: bbtbCat,
          icon: Icons.favorite_rounded,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildAdminStatusCard(
                title: 'BERAT BADAN (BB/U)',
                value: wLabel,
                statusLabel: bbStatusLabel,
                zscore: bbZ,
                category: bbCat,
                icon: Icons.monitor_weight_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildAdminStatusCard(
                title: age < 24 ? 'PANJANG BADAN (PB/U)' : 'TINGGI BADAN (TB/U)',
                value: hLabel,
                statusLabel: tbStatusLabel,
                zscore: tbZ,
                category: tbCat,
                icon: Icons.straighten_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdminStatusCardWide({
    required String title,
    required String statusLabel,
    required String? zscore,
    required String category,
    required IconData icon,
  }) {
    final gradient = _getCategoryGradient(category);
    final color = _getCategoryColor(category);
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color.withValues(alpha: 0.7),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          if (zscore != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Text(
                'Z = ${_formatZScore(zscore)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAdminStatusCard({
    required String title,
    required String value,
    required String statusLabel,
    required String? zscore,
    required String category,
    required IconData icon,
  }) {
    final gradient = _getCategoryGradient(category);
    final color = _getCategoryColor(category);
    
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (zscore != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Z=${_formatZScore(zscore)}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.7),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getCategoryGradient(String cat) {
    return switch (cat) {
      'good' => const [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
      'warning' => const [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
      'severe' => const [Color(0xFFFFEBEE), Color(0xFFFFCDD2)],
      _ => const [Color(0xFFF5F5F5), Color(0xFFE0E0E0)],
    };
  }

  Color _getCategoryColor(String cat) {
    return switch (cat) {
      'good' => const Color(0xFF2E7D32),
      'warning' => const Color(0xFFEF6C00),
      'severe' => const Color(0xFFC62828),
      _ => AppColors.textHint,
    };
  }

  String _getWeightCategory(String? zscoreStr) {
    if (zscoreStr == null) return 'unknown';
    final z = double.tryParse(zscoreStr);
    if (z == null) return 'unknown';
    if (z < -3.0) return 'severe';
    if (z >= -3.0 && z < -2.0) return 'warning';
    if (z >= -2.0 && z <= 1.0) return 'good';
    return 'warning';
  }

  String _getHeightCategory(String? zscoreStr) {
    if (zscoreStr == null) return 'unknown';
    final z = double.tryParse(zscoreStr);
    if (z == null) return 'unknown';
    if (z < -3.0) return 'severe';
    if (z >= -3.0 && z < -2.0) return 'warning';
    if (z >= -2.0 && z <= 3.0) return 'good';
    return 'good';
  }

  String _getWeightHeightCategory(String? status) {
    return switch (status) {
      'good' || 'normal' => 'good',
      'underweight' || 'stunted' || 'wasted' || 'possibleOverweight' => 'warning',
      'obese' || 'overweight' || 'severe' || 'severelyWasted' || 'severelyUnderweight' || 'over' => 'severe',
      _ => 'unknown',
    };
  }

  String _getWeightStatusShort(String? zscoreStr) {
    if (zscoreStr == null) return '-';
    final z = double.tryParse(zscoreStr);
    if (z == null) return '-';
    if (z < -3.0) return 'Sangat Kurang';
    if (z >= -3.0 && z < -2.0) return 'Kurang';
    if (z >= -2.0 && z <= 1.0) return 'Normal';
    return 'Risiko Lebih';
  }

  String _getHeightStatusShort(String? zscoreStr) {
    if (zscoreStr == null) return '-';
    final z = double.tryParse(zscoreStr);
    if (z == null) return '-';
    if (z < -3.0) return 'Sangat Pendek';
    if (z >= -3.0 && z < -2.0) return 'Pendek';
    if (z >= -2.0 && z <= 3.0) return 'Normal';
    return 'Tinggi';
  }

  String _getWeightHeightStatusShort(String? status) {
    return switch (status) {
      'obese' => 'Obesitas',
      'overweight' => 'Gizi Lebih',
      'possibleOverweight' => 'Berisiko Gizi Lebih',
      'normal' || 'good' => 'Gizi Baik',
      'wasted' || 'underweight' => 'Gizi Kurang',
      'severelyWasted' || 'severe' => 'Gizi Buruk',
      _ => '-',
    };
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
              begin: Alignment(-1.0 + (2.0 * controller.value), 0),
              end: Alignment(1.0 + (2.0 * controller.value), 0),
              colors: [
                AppColors.skeleton.withValues(alpha: 0.5),
                AppColors.skeleton,
                AppColors.skeleton.withValues(alpha: 0.5),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}
