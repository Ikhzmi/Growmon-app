class KpspResultModel {
  final String id;
  final String childId;
  final DateTime evaluatedAt;
  final int ageGroup; // 6, 9, 12, 15, 18, 21, 24
  final Map<String, bool> answers;
  final int score;
  final String interpretation; // 'appropriate'|'doubtful'|'deviation'
  final DateTime createdAt;

  const KpspResultModel({
    required this.id,
    required this.childId,
    required this.evaluatedAt,
    required this.ageGroup,
    required this.answers,
    required this.score,
    required this.interpretation,
    required this.createdAt,
  });

  String get interpretationLabel => switch (interpretation) {
        'appropriate' => 'Sesuai',
        'doubtful'    => 'Meragukan',
        'deviation'   => 'Penyimpangan',
        _             => '-',
      };

  factory KpspResultModel.fromJson(Map<String, dynamic> json) => KpspResultModel(
        id: json['id'] as String,
        childId: json['child_id'] as String,
        evaluatedAt: DateTime.parse(json['evaluated_at'] as String),
        ageGroup: json['age_group'] as int,
        answers: Map<String, bool>.from(json['answers'] as Map),
        score: json['score'] as int,
        interpretation: json['interpretation'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'child_id': childId,
        'evaluated_at': evaluatedAt.toIso8601String(),
        'age_group': ageGroup,
        'answers': answers,
        'score': score,
        'interpretation': interpretation,
        'created_at': createdAt.toIso8601String(),
      };
}
