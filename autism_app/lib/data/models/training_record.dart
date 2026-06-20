class TrainingRecord {
  final String id;
  final String userId;
  final String module; // language / social / cognitive
  final String subModule;
  final String? contentId;
  final int difficulty; // 1-10
  final double score; // 0-100
  final double accuracy; // 0-100
  final int durationSec;
  final int attempts;
  final String? mood; // happy / neutral / frustrated
  final String completedAt;

  const TrainingRecord({
    required this.id,
    required this.userId,
    required this.module,
    required this.subModule,
    this.contentId,
    this.difficulty = 1,
    this.score = 0,
    this.accuracy = 0,
    this.durationSec = 0,
    this.attempts = 1,
    this.mood,
    required this.completedAt,
  });

  TrainingRecord copyWith({
    String? id,
    String? userId,
    String? module,
    String? subModule,
    String? contentId,
    int? difficulty,
    double? score,
    double? accuracy,
    int? durationSec,
    int? attempts,
    String? mood,
    String? completedAt,
  }) {
    return TrainingRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      module: module ?? this.module,
      subModule: subModule ?? this.subModule,
      contentId: contentId ?? this.contentId,
      difficulty: difficulty ?? this.difficulty,
      score: score ?? this.score,
      accuracy: accuracy ?? this.accuracy,
      durationSec: durationSec ?? this.durationSec,
      attempts: attempts ?? this.attempts,
      mood: mood ?? this.mood,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'module': module,
      'sub_module': subModule,
      'content_id': contentId,
      'difficulty': difficulty,
      'score': score,
      'accuracy': accuracy,
      'duration_sec': durationSec,
      'attempts': attempts,
      'mood': mood,
      'completed_at': completedAt,
    };
  }

  factory TrainingRecord.fromMap(Map<String, dynamic> map) {
    return TrainingRecord(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      module: map['module'] as String,
      subModule: map['sub_module'] as String,
      contentId: map['content_id'] as String?,
      difficulty: map['difficulty'] as int? ?? 1,
      score: (map['score'] as num?)?.toDouble() ?? 0,
      accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0,
      durationSec: map['duration_sec'] as int? ?? 0,
      attempts: map['attempts'] as int? ?? 1,
      mood: map['mood'] as String?,
      completedAt: map['completed_at'] as String,
    );
  }
}