class TrainingContent {
  final String id;
  final String module;
  final String subModule;
  final int difficulty; // 1-10
  final String questionType; // multiple_choice / drag_match / voice / simulation
  final String contentData; // JSON
  final String? audioPath;
  final String? imagePath;
  final int version;

  const TrainingContent({
    required this.id,
    required this.module,
    required this.subModule,
    this.difficulty = 1,
    required this.questionType,
    required this.contentData,
    this.audioPath,
    this.imagePath,
    this.version = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'module': module,
      'sub_module': subModule,
      'difficulty': difficulty,
      'question_type': questionType,
      'content_data': contentData,
      'audio_path': audioPath,
      'image_path': imagePath,
      'version': version,
    };
  }

  factory TrainingContent.fromMap(Map<String, dynamic> map) {
    return TrainingContent(
      id: map['id'] as String,
      module: map['module'] as String,
      subModule: map['sub_module'] as String,
      difficulty: map['difficulty'] as int? ?? 1,
      questionType: map['question_type'] as String,
      contentData: map['content_data'] as String,
      audioPath: map['audio_path'] as String?,
      imagePath: map['image_path'] as String?,
      version: map['version'] as int? ?? 1,
    );
  }
}