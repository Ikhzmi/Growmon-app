class ParentModel {
  final String uid;
  final String fullName;
  final String phone;
  final int age;
  final String ethnicity;
  final String education;
  final String occupation;
  final String incomeRange;
  final String address;
  final String city;
  final String province;
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ParentModel({
    required this.uid,
    required this.fullName,
    required this.phone,
    required this.age,
    required this.ethnicity,
    required this.education,
    required this.occupation,
    required this.incomeRange,
    required this.address,
    required this.city,
    required this.province,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ParentModel.fromJson(Map<String, dynamic> json) => ParentModel(
        uid: json['uid'] as String,
        fullName: json['full_name'] as String,
        phone: json['phone'] as String,
        age: json['age'] as int,
        ethnicity: json['ethnicity'] as String,
        education: json['education'] as String,
        occupation: json['occupation'] as String,
        incomeRange: json['income_range'] as String,
        address: json['address'] as String,
        city: json['city'] as String,
        province: json['province'] as String,
        role: json['role'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'full_name': fullName,
        'phone': phone,
        'age': age,
        'ethnicity': ethnicity,
        'education': education,
        'occupation': occupation,
        'income_range': incomeRange,
        'address': address,
        'city': city,
        'province': province,
        'role': role,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
