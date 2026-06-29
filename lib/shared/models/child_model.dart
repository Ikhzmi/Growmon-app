import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/string_utils.dart';

/// Helper: Mengurai Timestamp Firestore atau String ISO8601 menjadi DateTime
DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

/// Model data anak
class ChildModel {
  ChildModel({
    required this.id,
    required this.parentUid,
    required String name,
    required this.birthDate,
    required this.gender,
    this.province,
    this.city,
    this.district,
    this.village,
    this.deliveryType = 'normal',
    this.deliveryTypeOther,
    this.immunizations = const [],
    this.photoUrl,
    this.createdAt,
  }) : name = StringUtils.toTitleCase(name);

  final String id;
  final String parentUid;
  final String name;
  final DateTime birthDate;
  final String gender;
  final String? province;
  final String? city;
  final String? district;
  final String? village;
  final String deliveryType;
  final String? deliveryTypeOther;
  final List<String> immunizations;
  final String? photoUrl;
  final DateTime? createdAt;

  /// Usia dalam bulan dihitung dari hari ini
  int get ageMonths => AppDateUtils.calculateAgeMonths(birthDate);

  /// Label usia yang ramah pengguna
  String get ageLabel => AppDateUtils.ageLabel(birthDate);

  bool get isMale {
    final g = gender.trim().toLowerCase();
    return g == 'l' || g == 'laki-laki' || g == 'laki - laki' || g == 'male';
  }

  factory ChildModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final photoUrl = data[FirestoreSchema.fPhotoUrl] as String?;

    return ChildModel(
      id: doc.id,
      parentUid: data[FirestoreSchema.fParentUid] as String? ?? '',
      name: data[FirestoreSchema.fName] as String? ?? '',
      birthDate:
          _parseDate(data[FirestoreSchema.fBirthDate]) ?? DateTime.now(),
      gender: data[FirestoreSchema.fGender] as String? ?? 'L',
      province: data[FirestoreSchema.fBirthProvince] as String?,
      city: data[FirestoreSchema.fBirthCity] as String?
          ?? data['birth_place'] as String?,
      district: data[FirestoreSchema.fBirthDistrict] as String?
          ?? data['kecamatan'] as String?,
      village: data[FirestoreSchema.fBirthVillage] as String?
          ?? data['kelurahan'] as String?,
      deliveryType: data[FirestoreSchema.fDeliveryType] as String? ?? 'normal',
      deliveryTypeOther: data[FirestoreSchema.fDeliveryTypeOther] as String?,
      immunizations: List<String>.from(
        data[FirestoreSchema.fImmunizations] ?? [],
      ),
      photoUrl: photoUrl,
      createdAt: _parseDate(data[FirestoreSchema.fCreatedAt]),
    );
  }

  Map<String, dynamic> toMap() => {
    FirestoreSchema.fParentUid: parentUid,
    FirestoreSchema.fName: name,
    FirestoreSchema.fBirthDate: Timestamp.fromDate(birthDate),
    FirestoreSchema.fGender: gender,
    if (province != null) FirestoreSchema.fBirthProvince: province,
    if (city != null) FirestoreSchema.fBirthCity: city,
    FirestoreSchema.fDeliveryType: deliveryType,
    if (deliveryTypeOther != null)
      FirestoreSchema.fDeliveryTypeOther: deliveryTypeOther,
    FirestoreSchema.fImmunizations: immunizations,
    if (photoUrl != null) FirestoreSchema.fPhotoUrl: photoUrl,
    if (district != null) FirestoreSchema.fBirthDistrict: district,
    if (village != null) FirestoreSchema.fBirthVillage: village,
  };

  Map<String, dynamic> toCacheMap() => {
    'id': id,
    FirestoreSchema.fChildId: id,
    FirestoreSchema.fParentUid: parentUid,
    FirestoreSchema.fName: name,
    FirestoreSchema.fBirthDate: birthDate.toIso8601String(),
    FirestoreSchema.fGender: gender,
    if (province != null) FirestoreSchema.fBirthProvince: province,
    if (city != null) FirestoreSchema.fBirthCity: city,
    FirestoreSchema.fDeliveryType: deliveryType,
    if (deliveryTypeOther != null)
      FirestoreSchema.fDeliveryTypeOther: deliveryTypeOther,
    FirestoreSchema.fImmunizations: immunizations,
    if (photoUrl != null) FirestoreSchema.fPhotoUrl: photoUrl,
    if (district != null) FirestoreSchema.fBirthDistrict: district,
    if (village != null) FirestoreSchema.fBirthVillage: village,
    if (createdAt != null) FirestoreSchema.fCreatedAt: createdAt!.toIso8601String(),
  };

  ChildModel copyWith({
    String? id,
    String? parentUid,
    String? name,
    DateTime? birthDate,
    String? gender,
    String? province,
    String? city,
    String? district,
    String? village,
    String? deliveryType,
    String? deliveryTypeOther,
    List<String>? immunizations,
    String? photoUrl,
  }) {
    return ChildModel(
      id: id ?? this.id,
      parentUid: parentUid ?? this.parentUid,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      province: province ?? this.province,
      city: city ?? this.city,
      district: district ?? this.district,
      village: village ?? this.village,
      deliveryType: deliveryType ?? this.deliveryType,
      deliveryTypeOther: deliveryTypeOther ?? this.deliveryTypeOther,
      immunizations: immunizations ?? this.immunizations,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
    );
  }
}
