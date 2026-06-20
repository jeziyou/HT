class User {
  final String id;
  final String name;
  final String birthDate; // ISO 8601
  final String? avatarPath;
  final int languageLevel; // 1-10
  final int socialLevel; // 1-10
  final int cognitiveLevel; // 1-10
  final int dailyLimitMin; // 每日训练时长上限
  final String pinHash; // bcrypt hash
  final bool syncEnabled;
  final String createdAt;
  final String updatedAt;

  const User({
    required this.id,
    required this.name,
    required this.birthDate,
    this.avatarPath,
    this.languageLevel = 1,
    this.socialLevel = 1,
    this.cognitiveLevel = 1,
    this.dailyLimitMin = 30,
    required this.pinHash,
    this.syncEnabled = false,
    required this.createdAt,
    required this.updatedAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? birthDate,
    String? avatarPath,
    int? languageLevel,
    int? socialLevel,
    int? cognitiveLevel,
    int? dailyLimitMin,
    String? pinHash,
    bool? syncEnabled,
    String? createdAt,
    String? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      avatarPath: avatarPath ?? this.avatarPath,
      languageLevel: languageLevel ?? this.languageLevel,
      socialLevel: socialLevel ?? this.socialLevel,
      cognitiveLevel: cognitiveLevel ?? this.cognitiveLevel,
      dailyLimitMin: dailyLimitMin ?? this.dailyLimitMin,
      pinHash: pinHash ?? this.pinHash,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'birth_date': birthDate,
      'avatar_path': avatarPath,
      'language_level': languageLevel,
      'social_level': socialLevel,
      'cognitive_level': cognitiveLevel,
      'daily_limit_min': dailyLimitMin,
      'pin_hash': pinHash,
      'sync_enabled': syncEnabled ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      name: map['name'] as String,
      birthDate: map['birth_date'] as String,
      avatarPath: map['avatar_path'] as String?,
      languageLevel: map['language_level'] as int? ?? 1,
      socialLevel: map['social_level'] as int? ?? 1,
      cognitiveLevel: map['cognitive_level'] as int? ?? 1,
      dailyLimitMin: map['daily_limit_min'] as int? ?? 30,
      pinHash: map['pin_hash'] as String,
      syncEnabled: (map['sync_enabled'] as int? ?? 0) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  /// 计算月龄
  int get ageInMonths {
    final birth = DateTime.tryParse(birthDate);
    if (birth == null) return 0;
    final now = DateTime.now();
    return (now.year - birth.year) * 12 + (now.month - birth.month);
  }
}