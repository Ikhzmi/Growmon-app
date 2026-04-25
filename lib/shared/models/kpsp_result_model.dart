import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/firebase/firestore_schema.dart';

/// Interpretasi hasil KPSP
enum KpspInterpretation {
  appropriate, // Sesuai (skor 9-10)
  doubtful, // Meragukan (skor 7-8)
  deviation, // Kemungkinan Penyimpangan (skor ≤ 6)
}

extension KpspInterpretationExt on KpspInterpretation {
  String get label => switch (this) {
    KpspInterpretation.appropriate => 'Sesuai Perkembangan',
    KpspInterpretation.doubtful => 'Meragukan',
    KpspInterpretation.deviation => 'Kemungkinan Penyimpangan',
  };

  String get code => name; // 'appropriate'|'doubtful'|'deviation'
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
  final int ageGroup; // 6, 9, 12, 15, 18, 21, 24

  /// Map jawaban per nomor soal: {'q1': true, 'q2': false, ...}
  final Map<String, bool> answers;

  final int score; // 0-10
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
          (d[FirestoreSchema.fEvaluatedAt] as Timestamp?)?.toDate() ??
          DateTime.now(),
      ageGroup: (d[FirestoreSchema.fAgeGroup] as num?)?.toInt() ?? 6,
      answers: rawAnswers.map((key, value) => MapEntry(key, value as bool)),
      score: score,
      interpretation: interpretation,
      createdAt: (d[FirestoreSchema.fCreatedAt] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    FirestoreSchema.fChildId: childId,
    FirestoreSchema.fEvaluatedAt: Timestamp.fromDate(evaluatedAt),
    FirestoreSchema.fAgeGroup: ageGroup,
    FirestoreSchema.fAnswers: answers,
    FirestoreSchema.fScore: score,
    FirestoreSchema.fInterpretation: interpretation.code,
    FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
  };

  bool get isAppropriate => interpretation == KpspInterpretation.appropriate;
}
