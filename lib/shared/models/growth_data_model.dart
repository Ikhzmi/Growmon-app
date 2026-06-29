import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';

/// Helper: Mengurai Timestamp Firestore atau String ISO8601 menjadi DateTime
DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

/// Model satu record pengukuran pertumbuhan beserta hasil Z-Score
class GrowthDataModel {
  const GrowthDataModel({
    required this.id,
    required this.childId,
    required this.measuredAt,
    required this.ageMonths,
    required this.weightKg,
    required this.heightCm,
    this.zscoreWfa,
    this.zscoreLhfa,
    this.zscoreWfl,
    this.nutritionalStatus,
    this.createdAt,
  });

  final String id;
  final String childId;
  final DateTime measuredAt;
  final int ageMonths;
  final double weightKg;
  final double heightCm;

  final double? zscoreWfa;
  final double? zscoreLhfa;
  final double? zscoreWfl;

  final String? nutritionalStatus;
  final DateTime? createdAt;

  factory GrowthDataModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return GrowthDataModel(
      id: doc.id,
      childId: d[FirestoreSchema.fChildId] as String? ?? '',
      measuredAt:
          _parseDate(d[FirestoreSchema.fMeasuredAt]) ?? DateTime.now(),
      ageMonths: (d[FirestoreSchema.fAgeMonths] as num?)?.toInt() ?? 0,
      weightKg: (d[FirestoreSchema.fWeightKg] as num?)?.toDouble() ?? 0,
      heightCm: (d[FirestoreSchema.fHeightCm] as num?)?.toDouble() ?? 0,
      zscoreWfa: (d[FirestoreSchema.fZscoreWfa] as num?)?.toDouble(),
      zscoreLhfa: (d[FirestoreSchema.fZscoreLhfa] as num?)?.toDouble(),
      zscoreWfl: (d[FirestoreSchema.fZscoreWfl] as num?)?.toDouble(),
      nutritionalStatus: d[FirestoreSchema.fNutritionalStatus] as String?,
      createdAt: _parseDate(d[FirestoreSchema.fCreatedAt]),
    );
  }

  Map<String, dynamic> toMap() => {
    FirestoreSchema.fChildId: childId,
    FirestoreSchema.fMeasuredAt: Timestamp.fromDate(measuredAt),
    FirestoreSchema.fAgeMonths: ageMonths,
    FirestoreSchema.fWeightKg: weightKg,
    FirestoreSchema.fHeightCm: heightCm,
    if (zscoreWfa != null) FirestoreSchema.fZscoreWfa: zscoreWfa,
    if (zscoreLhfa != null) FirestoreSchema.fZscoreLhfa: zscoreLhfa,
    if (zscoreWfl != null) FirestoreSchema.fZscoreWfl: zscoreWfl,
    if (nutritionalStatus != null)
      FirestoreSchema.fNutritionalStatus: nutritionalStatus,
    FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
  };

  /// Map khusus untuk cache Hive — tanpa Firestore types
  Map<String, dynamic> toCacheMap() => {
    'id': id,
    'child_id': childId,
    FirestoreSchema.fMeasuredAt: measuredAt.toIso8601String(),
    FirestoreSchema.fAgeMonths: ageMonths,
    FirestoreSchema.fWeightKg: weightKg,
    FirestoreSchema.fHeightCm: heightCm,
    if (zscoreWfa != null) FirestoreSchema.fZscoreWfa: zscoreWfa,
    if (zscoreLhfa != null) FirestoreSchema.fZscoreLhfa: zscoreLhfa,
    if (zscoreWfl != null) FirestoreSchema.fZscoreWfl: zscoreWfl,
    if (nutritionalStatus != null)
      FirestoreSchema.fNutritionalStatus: nutritionalStatus,
  };

  bool get isGood => nutritionalStatus == 'good';

  GrowthDataModel copyWith({
    String? id,
    String? childId,
    DateTime? measuredAt,
    int? ageMonths,
    double? weightKg,
    double? heightCm,
    double? zscoreWfa,
    double? zscoreLhfa,
    double? zscoreWfl,
    String? nutritionalStatus,
    DateTime? createdAt,
  }) {
    return GrowthDataModel(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      measuredAt: measuredAt ?? this.measuredAt,
      ageMonths: ageMonths ?? this.ageMonths,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      zscoreWfa: zscoreWfa ?? this.zscoreWfa,
      zscoreLhfa: zscoreLhfa ?? this.zscoreLhfa,
      zscoreWfl: zscoreWfl ?? this.zscoreWfl,
      nutritionalStatus: nutritionalStatus ?? this.nutritionalStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}