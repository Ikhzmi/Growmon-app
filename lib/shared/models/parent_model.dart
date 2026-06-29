import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../core/utils/string_utils.dart';

/// Helper: Mengurai Timestamp Firestore atau String ISO8601 menjadi DateTime
DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

/// Model profil orang tua
class ParentModel {
  ParentModel({
    required this.uid,
    required String fullName,
    required this.phone,
    this.age,
    this.ethnicity,
    this.education,
    this.occupation,
    this.incomeRange,
    this.address,
    this.city,
    this.province,
    this.district,
    this.village,
    this.role = 'parent',
    this.fcmToken,
    this.photoUrl,
    this.authProvider,
    this.createdAt,
    this.updatedAt,
  }) : fullName = StringUtils.toTitleCase(fullName);

  final String uid;
  final String fullName;
  final String phone;
  final int? age;
  final String? ethnicity;
  final String? education;
  final String? occupation;
  final String? incomeRange;
  final String? address;
  final String? city;
  final String? province;
  final String? district;
  final String? village;
  final String role;
  final String? fcmToken;
  final String? photoUrl;
  final String? authProvider;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ParentModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ParentModel(
      uid: data[FirestoreSchema.fUid] as String? ?? doc.id,
      fullName: data[FirestoreSchema.fFullName] as String? ?? '',
      phone: data[FirestoreSchema.fPhone] as String? ?? '',
      age: data[FirestoreSchema.fAge] as int?,
      ethnicity: data[FirestoreSchema.fEthnicity] as String?,
      education: data[FirestoreSchema.fEducation] as String?,
      occupation: data[FirestoreSchema.fOccupation] as String?,
      incomeRange: data[FirestoreSchema.fIncomeRange] as String?,
      address: data[FirestoreSchema.fAddress] as String?,
      city: data[FirestoreSchema.fCity] as String?,
      province: data[FirestoreSchema.fProvince] as String?,
      district: data[FirestoreSchema.fDistrict] as String? ?? data['kecamatan'] as String?,
      village: data[FirestoreSchema.fVillage] as String? ?? data['kelurahan'] as String?,
      role: data[FirestoreSchema.fRole] as String? ?? 'parent',
      fcmToken: data[FirestoreSchema.fFcmToken] as String?,
      photoUrl: data[FirestoreSchema.fPhotoUrl] as String?,
      authProvider: data[FirestoreSchema.fAuthProvider] as String?,
      createdAt: _parseDate(data[FirestoreSchema.fCreatedAt]),
      updatedAt: _parseDate(data[FirestoreSchema.fUpdatedAt]),
    );
  }

  factory ParentModel.fromMap(Map<String, dynamic> data, String uid) {
    return ParentModel(
      uid: uid,
      fullName: data[FirestoreSchema.fFullName] as String? ?? '',
      phone: data[FirestoreSchema.fPhone] as String? ?? '',
      age: data[FirestoreSchema.fAge] as int?,
      ethnicity: data[FirestoreSchema.fEthnicity] as String?,
      education: data[FirestoreSchema.fEducation] as String?,
      occupation: data[FirestoreSchema.fOccupation] as String?,
      incomeRange: data[FirestoreSchema.fIncomeRange] as String?,
      address: data[FirestoreSchema.fAddress] as String?,
      city: data[FirestoreSchema.fCity] as String?,
      province: data[FirestoreSchema.fProvince] as String?,
      district: data[FirestoreSchema.fDistrict] as String? ?? data['kecamatan'] as String?,
      village: data[FirestoreSchema.fVillage] as String? ?? data['kelurahan'] as String?,
      role: data[FirestoreSchema.fRole] as String? ?? 'parent',
      fcmToken: data[FirestoreSchema.fFcmToken] as String?,
      photoUrl: data[FirestoreSchema.fPhotoUrl] as String?,
      authProvider: data[FirestoreSchema.fAuthProvider] as String?,
    );
  }

  factory ParentModel.fromJson(Map<String, dynamic> json) =>
      ParentModel.fromMap(json, json['uid'] as String? ?? '');

  Map<String, dynamic> toMap() => {
    FirestoreSchema.fUid: uid,
    FirestoreSchema.fFullName: fullName,
    FirestoreSchema.fPhone: phone,
    if (age != null) FirestoreSchema.fAge: age,
    if (ethnicity != null) FirestoreSchema.fEthnicity: ethnicity,
    if (education != null) FirestoreSchema.fEducation: education,
    if (occupation != null) FirestoreSchema.fOccupation: occupation,
    if (incomeRange != null) FirestoreSchema.fIncomeRange: incomeRange,
    if (address != null) FirestoreSchema.fAddress: address,
    if (city != null) FirestoreSchema.fCity: city,
    if (province != null) FirestoreSchema.fProvince: province,
    if (district != null) FirestoreSchema.fDistrict: district,
    if (village != null) FirestoreSchema.fVillage: village,
    FirestoreSchema.fRole: role,
    if (fcmToken != null) FirestoreSchema.fFcmToken: fcmToken,
    if (photoUrl != null) FirestoreSchema.fPhotoUrl: photoUrl,
    if (authProvider != null) FirestoreSchema.fAuthProvider: authProvider,
  };

  /// Gunakan [toMap] untuk kode baru.
  Map<String, dynamic> toJson() => toMap();

  bool get isAdmin => role == 'admin';

  bool get isProfileComplete =>
      age != null && education != null && address != null && province != null;

  ParentModel copyWith({
    String? fullName,
    String? phone,
    int? age,
    String? ethnicity,
    String? education,
    String? occupation,
    String? incomeRange,
    String? address,
    String? city,
    String? province,
    String? district,
    String? village,
    String? fcmToken,
    String? photoUrl,
    String? authProvider,
  }) {
    return ParentModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      ethnicity: ethnicity ?? this.ethnicity,
      education: education ?? this.education,
      occupation: occupation ?? this.occupation,
      incomeRange: incomeRange ?? this.incomeRange,
      address: address ?? this.address,
      city: city ?? this.city,
      province: province ?? this.province,
      district: district ?? this.district,
      village: village ?? this.village,
      role: role,
      fcmToken: fcmToken ?? this.fcmToken,
      photoUrl: photoUrl ?? this.photoUrl,
      authProvider: authProvider ?? this.authProvider,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
