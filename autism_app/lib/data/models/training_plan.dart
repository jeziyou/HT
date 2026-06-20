class TrainingPlan {
  final String id;
  final String userId;
  final int dayOfWeek; // 0=周日, 6=周六
  final String module;
  final int durationMin;
  final bool isActive;

  const TrainingPlan({
    required this.id,
    required this.userId,
    required this.dayOfWeek,
    required this.module,
    this.durationMin = 10,
    this.isActive = true,
  });

  TrainingPlan copyWith({
    String? id,
    String? userId,
    int? dayOfWeek,
    String? module,
    int? durationMin,
    bool? isActive,
  }) {
    return TrainingPlan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      module: module ?? this.module,
      durationMin: durationMin ?? this.durationMin,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'day_of_week': dayOfWeek,
      'module': module,
      'duration_min': durationMin,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory TrainingPlan.fromMap(Map<String, dynamic> map) {
    return TrainingPlan(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      dayOfWeek: map['day_of_week'] as int,
      module: map['module'] as String,
      durationMin: map['duration_min'] as int? ?? 10,
      isActive: (map['is_active'] as int? ?? 1) == 1,
    );
  }
}