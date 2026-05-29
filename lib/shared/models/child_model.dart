import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/string_utils.dart';

/// Model data anak
class ChildModel {
  ChildModel({
    required this.id,
    required this.parentUid,
    required String name,
    required this.birthDate,
    required this.gender,
    this.birthPlace,
    this.deliveryType = 'normal',
    this.deliveryTypeOther,
    this.immunizations = const [],
    this.photoUrl,
    this.createdAt,
    this.kecamatan,
    this.kelurahan,
  }) : name = StringUtils.toTitleCase(name);

  final String id;
  final String parentUid;
  final String name;
  final DateTime birthDate;
  final String gender;
  final String? birthPlace;
  final String deliveryType;
  final String? deliveryTypeOther;
  final List<String> immunizations;
  final String? photoUrl;
  final DateTime? createdAt;
  final String? kecamatan;
  final String? kelurahan;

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
          (data[FirestoreSchema.fBirthDate] as Timestamp?)?.toDate() ??
          DateTime.now(),
      gender: data[FirestoreSchema.fGender] as String? ?? 'L',
      birthPlace: data[FirestoreSchema.fBirthPlace] as String?,
      deliveryType: data[FirestoreSchema.fDeliveryType] as String? ?? 'normal',
      deliveryTypeOther: data[FirestoreSchema.fDeliveryTypeOther] as String?,
      immunizations: List<String>.from(
        data[FirestoreSchema.fImmunizations] ?? [],
      ),
      photoUrl: photoUrl,
      createdAt: (data[FirestoreSchema.fCreatedAt] as Timestamp?)?.toDate(),
      kecamatan: data[FirestoreSchema.fKecamatan] as String?,
      kelurahan: data[FirestoreSchema.fKelurahan] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    FirestoreSchema.fParentUid: parentUid,
    FirestoreSchema.fName: name,
    FirestoreSchema.fBirthDate: Timestamp.fromDate(birthDate),
    FirestoreSchema.fGender: gender,
    if (birthPlace != null) FirestoreSchema.fBirthPlace: birthPlace,
    FirestoreSchema.fDeliveryType: deliveryType,
    if (deliveryTypeOther != null)
      FirestoreSchema.fDeliveryTypeOther: deliveryTypeOther,
    FirestoreSchema.fImmunizations: immunizations,
    if (photoUrl != null) FirestoreSchema.fPhotoUrl: photoUrl,
    if (kecamatan != null) FirestoreSchema.fKecamatan: kecamatan,
    if (kelurahan != null) FirestoreSchema.fKelurahan: kelurahan,
  };

  ChildModel copyWith({
    String? id,
    String? parentUid,
    String? name,
    DateTime? birthDate,
    String? gender,
    String? birthPlace,
    String? deliveryType,
    String? deliveryTypeOther,
    List<String>? immunizations,
    String? photoUrl,
    String? kecamatan,
    String? kelurahan,
  }) {
    return ChildModel(
      id: id ?? this.id,
      parentUid: parentUid ?? this.parentUid,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      birthPlace: birthPlace ?? this.birthPlace,
      deliveryType: deliveryType ?? this.deliveryType,
      deliveryTypeOther: deliveryTypeOther ?? this.deliveryTypeOther,
      immunizations: immunizations ?? this.immunizations,
      photoUrl: photoUrl ?? this.photoUrl,
      kecamatan: kecamatan ?? this.kecamatan,
      kelurahan: kelurahan ?? this.kelurahan,
      createdAt: createdAt,
    );
  }
}
