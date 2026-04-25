class ChildModel {
  final String id;
  final String parentUid;
  final String name;
  final DateTime birthDate;
  final String birthPlace;
  final String gender; // 'L' | 'P'
  final String deliveryType; // 'normal' | 'caesar' | 'other'
  final String? deliveryTypeOther;
  final List<String> immunizations;
  final DateTime createdAt;

  const ChildModel({
    required this.id,
    required this.parentUid,
    required this.name,
    required this.birthDate,
    required this.birthPlace,
    required this.gender,
    required this.deliveryType,
    this.deliveryTypeOther,
    required this.immunizations,
    required this.createdAt,
  });

  int get ageMonths {
    final now = DateTime.now();
    return (now.year - birthDate.year) * 12 + (now.month - birthDate.month);
  }

  String get ageLabel {
    final months = ageMonths;
    if (months >= 12) {
      final years = months ~/ 12;
      final rem   = months % 12;
      if (rem == 0) return '$years tahun';
      return '$years tahun $rem bulan';
    }
    return '$months bulan';
  }

  factory ChildModel.fromJson(Map<String, dynamic> json) => ChildModel(
        id: json['id'] as String,
        parentUid: json['parent_uid'] as String,
        name: json['name'] as String,
        birthDate: DateTime.parse(json['birth_date'] as String),
        birthPlace: json['birth_place'] as String,
        gender: json['gender'] as String,
        deliveryType: json['delivery_type'] as String,
        deliveryTypeOther: json['delivery_type_other'] as String?,
        immunizations: List<String>.from(json['immunizations'] as List),
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'parent_uid': parentUid,
        'name': name,
        'birth_date': birthDate.toIso8601String(),
        'birth_place': birthPlace,
        'gender': gender,
        'delivery_type': deliveryType,
        if (deliveryTypeOther != null) 'delivery_type_other': deliveryTypeOther,
        'immunizations': immunizations,
        'created_at': createdAt.toIso8601String(),
      };
}
