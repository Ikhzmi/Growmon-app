import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../core/utils/string_utils.dart';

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
    this.kecamatan,
    this.kelurahan,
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
  final String? kecamatan;
  final String? kelurahan;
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
      kecamatan: data[FirestoreSchema.fKecamatan] as String?,
      kelurahan: data[FirestoreSchema.fKelurahan] as String?,
      role: data[FirestoreSchema.fRole] as String? ?? 'parent',
      fcmToken: data[FirestoreSchema.fFcmToken] as String?,
      photoUrl: data[FirestoreSchema.fPhotoUrl] as String?,
      authProvider: data[FirestoreSchema.fAuthProvider] as String?,
      createdAt: (data[FirestoreSchema.fCreatedAt] as Timestamp?)?.toDate(),
      updatedAt: (data[FirestoreSchema.fUpdatedAt] as Timestamp?)?.toDate(),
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
      kecamatan: data[FirestoreSchema.fKecamatan] as String?,
      kelurahan: data[FirestoreSchema.fKelurahan] as String?,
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
    if (kecamatan != null) FirestoreSchema.fKecamatan: kecamatan,
    if (kelurahan != null) FirestoreSchema.fKelurahan: kelurahan,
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
    String? kecamatan,
    String? kelurahan,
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
      kecamatan: kecamatan ?? this.kecamatan,
      kelurahan: kelurahan ?? this.kelurahan,
      role: role,
      fcmToken: fcmToken ?? this.fcmToken,
      photoUrl: photoUrl ?? this.photoUrl,
      authProvider: authProvider ?? this.authProvider,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
