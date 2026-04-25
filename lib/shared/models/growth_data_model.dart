class GrowthDataModel {
  final String id;
  final String childId;
  final DateTime measuredAt;
  final int ageMonths;
  final double weightKg;
  final double heightCm;
  final double? headCircumferenceCm;
  final double zscoreWfa;
  final double zscoreLhfa;
  final double zscoreWfl;
  final double? zscoreHcfa;
  final String nutritionalStatus; // 'good'|'under'|'severe'|'over'|'obese'
  final DateTime createdAt;

  const GrowthDataModel({
    required this.id,
    required this.childId,
    required this.measuredAt,
    required this.ageMonths,
    required this.weightKg,
    required this.heightCm,
    this.headCircumferenceCm,
    required this.zscoreWfa,
    required this.zscoreLhfa,
    required this.zscoreWfl,
    this.zscoreHcfa,
    required this.nutritionalStatus,
    required this.createdAt,
  });

  factory GrowthDataModel.fromJson(Map<String, dynamic> json) => GrowthDataModel(
        id: json['id'] as String,
        childId: json['child_id'] as String,
        measuredAt: DateTime.parse(json['measured_at'] as String),
        ageMonths: json['age_months'] as int,
        weightKg: (json['weight_kg'] as num).toDouble(),
        heightCm: (json['height_cm'] as num).toDouble(),
        headCircumferenceCm: (json['head_circumference_cm'] as num?)?.toDouble(),
        zscoreWfa: (json['zscore_wfa'] as num).toDouble(),
        zscoreLhfa: (json['zscore_lhfa'] as num).toDouble(),
        zscoreWfl: (json['zscore_wfl'] as num).toDouble(),
        zscoreHcfa: (json['zscore_hcfa'] as num?)?.toDouble(),
        nutritionalStatus: json['nutritional_status'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'child_id': childId,
        'measured_at': measuredAt.toIso8601String(),
        'age_months': ageMonths,
        'weight_kg': weightKg,
        'height_cm': heightCm,
        if (headCircumferenceCm != null) 'head_circumference_cm': headCircumferenceCm,
        'zscore_wfa': zscoreWfa,
        'zscore_lhfa': zscoreLhfa,
        'zscore_wfl': zscoreWfl,
        if (zscoreHcfa != null) 'zscore_hcfa': zscoreHcfa,
        'nutritional_status': nutritionalStatus,
        'created_at': createdAt.toIso8601String(),
      };
}
