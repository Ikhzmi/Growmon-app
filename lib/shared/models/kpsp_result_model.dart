import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';

/// Helper: Mengurai Timestamp Firestore atau String ISO8601 menjadi DateTime
DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  if (value is Timestamp) return value.toDate();
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  return null;
}

/// Interpretasi hasil KPSP
enum KpspInterpretation {
  appropriate,
  doubtful,
  deviation;

  /// Label untuk ditampilkan ke user
  String get label {
    switch (this) {
      case KpspInterpretation.appropriate:
        return 'Sesuai Perkembangan';
      case KpspInterpretation.doubtful:
        return 'Meragukan';
      case KpspInterpretation.deviation:
        return 'Kemungkinan Penyimpangan';
    }
  }

  /// Code untuk disimpan ke database
  String get code {
    switch (this) {
      case KpspInterpretation.appropriate:
        return 'appropriate';
      case KpspInterpretation.doubtful:
        return 'doubtful';
      case KpspInterpretation.deviation:
        return 'deviation';
    }
  }
}

/// Model hasil evaluasi KPSP
class KpspResultModel {
  const KpspResultModel({
    required this.id,
    required this.childId,
    required this.evaluatedAt,
    required this.ageGroup,
    required this.answers,
    required this.score,
    required this.interpretation,
    this.createdAt,
  });

  final String id;
  final String childId;
  final DateTime evaluatedAt;
  final int ageGroup;

  /// Map jawaban per nomor soal: {'q1': true, 'q2': false, ...}
  final Map<String, bool> answers;

  final int score;
  final KpspInterpretation interpretation;
  final DateTime? createdAt;

  static KpspInterpretation _interpretScore(int score) {
    if (score >= 9) return KpspInterpretation.appropriate;
    if (score >= 7) return KpspInterpretation.doubtful;
    return KpspInterpretation.deviation;
  }

  factory KpspResultModel.fromScore({
    required String id,
    required String childId,
    required int ageGroup,
    required Map<String, bool> answers,
  }) {
    final score = answers.values.where((v) => v).length;
    return KpspResultModel(
      id: id,
      childId: childId,
      evaluatedAt: DateTime.now(),
      ageGroup: ageGroup,
      answers: answers,
      score: score,
      interpretation: _interpretScore(score),
    );
  }

  factory KpspResultModel.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    final score = (d[FirestoreSchema.fScore] as num?)?.toInt() ?? 0;
    final interpreStr =
        d[FirestoreSchema.fInterpretation] as String? ?? 'deviation';
    final interpretation = KpspInterpretation.values.firstWhere(
      (e) => e.code == interpreStr,
      orElse: () => KpspInterpretation.deviation,
    );

    final rawAnswers = Map<String, dynamic>.from(
      d[FirestoreSchema.fAnswers] as Map? ?? {},
    );

    return KpspResultModel(
      id: doc.id,
      childId: d[FirestoreSchema.fChildId] as String? ?? '',
      evaluatedAt:
          _parseDate(d[FirestoreSchema.fEvaluatedAt]) ?? DateTime.now(),
      ageGroup: (d[FirestoreSchema.fAgeGroup] as num?)?.toInt() ?? 6,
      answers: rawAnswers.map((key, value) => MapEntry(key, value as bool)),
      score: score,
      interpretation: interpretation,
      createdAt: _parseDate(d[FirestoreSchema.fCreatedAt]),
    );
  }

  Map<String, dynamic> toMap() => {
    FirestoreSchema.fChildId: childId,
    FirestoreSchema.fEvaluatedAt: Timestamp.fromDate(evaluatedAt),
    FirestoreSchema.fAgeGroup: ageGroup,
    FirestoreSchema.fAnswers: answers,
    FirestoreSchema.fScore: score,
    FirestoreSchema.fInterpretation: interpretation.code,
  };

  /// Map khusus untuk cache Hive — tanpa Firestore types
  Map<String, dynamic> toCacheMap() => {
    'id': id,
    'child_id': childId,
    FirestoreSchema.fEvaluatedAt: evaluatedAt.toIso8601String(),
    FirestoreSchema.fAgeGroup: ageGroup,
    FirestoreSchema.fAnswers: answers,
    FirestoreSchema.fScore: score,
    FirestoreSchema.fInterpretation: interpretation.code,
    if (createdAt != null)
      FirestoreSchema.fCreatedAt: createdAt!.toIso8601String(),
  };

  bool get isAppropriate => interpretation == KpspInterpretation.appropriate;

  KpspResultModel copyWith({
    String? id,
    String? childId,
    DateTime? evaluatedAt,
    int? ageGroup,
    Map<String, bool>? answers,
    int? score,
    KpspInterpretation? interpretation,
    DateTime? createdAt,
  }) {
    return KpspResultModel(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      evaluatedAt: evaluatedAt ?? this.evaluatedAt,
      ageGroup: ageGroup ?? this.ageGroup,
      answers: answers ?? this.answers,
      score: score ?? this.score,
      interpretation: interpretation ?? this.interpretation,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
