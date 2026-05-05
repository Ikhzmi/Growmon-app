import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';

/// Model satu record pengukuran pertumbuhan beserta hasil Z-Score
class GrowthDataModel {
  const GrowthDataModel({
    required this.id,
    required this.childId,
    required this.measuredAt,
    required this.ageMonths,
    required this.weightKg,
    required this.heightCm,
    this.headCircCm,
    this.zscoreWfa,
    this.zscoreLhfa,
    this.zscoreWfl,
    this.zscoreHcfa,
    this.nutritionalStatus,
    this.createdAt,
  });

  final String id;
  final String childId;
  final DateTime measuredAt;
  final int ageMonths;
  final double weightKg;
  final double heightCm;
  final double? headCircCm;

  // Z-Score results
  final double? zscoreWfa;  // Weight for Age
  final double? zscoreLhfa; // Length/Height for Age
  final double? zscoreWfl;  // Weight for Length
  final double? zscoreHcfa; // Head Circumference for Age

  final String? nutritionalStatus; // 'good'|'under'|'severe'|'over'|'obese'
  final DateTime? createdAt;

  factory GrowthDataModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return GrowthDataModel(
      id: doc.id,
      childId: d[FirestoreSchema.fChildId] as String? ?? '',
      measuredAt:
          (d[FirestoreSchema.fMeasuredAt] as Timestamp?)?.toDate() ??
          DateTime.now(),
      ageMonths: (d[FirestoreSchema.fAgeMonths] as num?)?.toInt() ?? 0,
      weightKg: (d[FirestoreSchema.fWeightKg] as num?)?.toDouble() ?? 0,
      heightCm: (d[FirestoreSchema.fHeightCm] as num?)?.toDouble() ?? 0,
      headCircCm: (d[FirestoreSchema.fHeadCircCm] as num?)?.toDouble(),
      zscoreWfa: (d[FirestoreSchema.fZscoreWfa] as num?)?.toDouble(),
      zscoreLhfa: (d[FirestoreSchema.fZscoreLhfa] as num?)?.toDouble(),
      zscoreWfl: (d[FirestoreSchema.fZscoreWfl] as num?)?.toDouble(),
      zscoreHcfa: (d[FirestoreSchema.fZscoreHcfa] as num?)?.toDouble(),
      nutritionalStatus: d[FirestoreSchema.fNutritionalStatus] as String?,
      createdAt: (d[FirestoreSchema.fCreatedAt] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    FirestoreSchema.fChildId: childId,
    FirestoreSchema.fMeasuredAt: Timestamp.fromDate(measuredAt),
    FirestoreSchema.fAgeMonths: ageMonths,
    FirestoreSchema.fWeightKg: weightKg,
    FirestoreSchema.fHeightCm: heightCm,
    if (headCircCm != null) FirestoreSchema.fHeadCircCm: headCircCm,
    if (zscoreWfa != null) FirestoreSchema.fZscoreWfa: zscoreWfa,
    if (zscoreLhfa != null) FirestoreSchema.fZscoreLhfa: zscoreLhfa,
    if (zscoreWfl != null) FirestoreSchema.fZscoreWfl: zscoreWfl,
    if (zscoreHcfa != null) FirestoreSchema.fZscoreHcfa: zscoreHcfa,
    if (nutritionalStatus != null)
      FirestoreSchema.fNutritionalStatus: nutritionalStatus,
    FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
  };

  /// Map khusus untuk cache Hive — tanpa Firestore types
  Map<String, dynamic> toCacheMap() => {
    'id': id,
    FirestoreSchema.fChildId: childId,
    FirestoreSchema.fMeasuredAt: measuredAt.toIso8601String(),
    FirestoreSchema.fAgeMonths: ageMonths,
    FirestoreSchema.fWeightKg: weightKg,
    FirestoreSchema.fHeightCm: heightCm,
    if (headCircCm != null) FirestoreSchema.fHeadCircCm: headCircCm,
    if (zscoreWfa != null) FirestoreSchema.fZscoreWfa: zscoreWfa,
    if (zscoreLhfa != null) FirestoreSchema.fZscoreLhfa: zscoreLhfa,
    if (zscoreWfl != null) FirestoreSchema.fZscoreWfl: zscoreWfl,
    if (zscoreHcfa != null) FirestoreSchema.fZscoreHcfa: zscoreHcfa,
    if (nutritionalStatus != null)
      FirestoreSchema.fNutritionalStatus: nutritionalStatus,
  };

  bool get isGood => nutritionalStatus == 'good';
}