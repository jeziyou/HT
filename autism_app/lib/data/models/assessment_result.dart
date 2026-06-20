class AssessmentResult {
  final String id;
  final String userId;
  final double languageScore; // 0-100
  final double socialScore; // 0-100
  final double cognitiveScore; // 0-100
  final int overallLevel; // 1-10
  final String assessedAt;

  const AssessmentResult({
    required this.id,
    required this.userId,
    this.languageScore = 0,
    this.socialScore = 0,
    this.cognitiveScore = 0,
    this.overallLevel = 1,
    required this.assessedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'language_score': languageScore,
      'social_score': socialScore,
      'cognitive_score': cognitiveScore,
      'overall_level': overallLevel,
      'assessed_at': assessedAt,
    };
  }

  factory AssessmentResult.fromMap(Map<String, dynamic> map) {
    return AssessmentResult(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      languageScore: (map['language_score'] as num?)?.toDouble() ?? 0,
      socialScore: (map['social_score'] as num?)?.toDouble() ?? 0,
      cognitiveScore: (map['cognitive_score'] as num?)?.toDouble() ?? 0,
      overallLevel: map['overall_level'] as int? ?? 1,
      assessedAt: map['assessed_at'] as String,
    );
  }
}