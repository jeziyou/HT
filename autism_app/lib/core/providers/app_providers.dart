import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/database/database_helper.dart';
import '../../data/dao/user_dao.dart';
import '../../data/dao/training_record_dao.dart';
import '../../data/dao/training_content_dao.dart';
import '../../data/dao/training_plan_dao.dart';
import '../../data/dao/assessment_result_dao.dart';
import '../../data/models/user.dart';
import '../../data/models/training_record.dart';
import '../../data/models/training_content.dart';
import '../../data/models/training_plan.dart';
import '../../data/models/assessment_result.dart';
import '../../services/engine/training_engine.dart';
import '../../core/constants/app_constants.dart';

// ========== 数据库 Provider ==========

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

final userDaoProvider = Provider<UserDao>((ref) {
  return UserDao();
});

final trainingRecordDaoProvider = Provider<TrainingRecordDao>((ref) {
  return TrainingRecordDao();
});

final trainingContentDaoProvider = Provider<TrainingContentDao>((ref) {
  return TrainingContentDao();
});

final trainingPlanDaoProvider = Provider<TrainingPlanDao>((ref) {
  return TrainingPlanDao();
});

final assessmentResultDaoProvider = Provider<AssessmentResultDao>((ref) {
  return AssessmentResultDao();
});

final trainingEngineProvider = Provider<TrainingEngine>((ref) {
  return TrainingEngine();
});

// ========== 用户状态 ==========

final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, User?>((ref) {
  return CurrentUserNotifier(ref.read(userDaoProvider));
});

class CurrentUserNotifier extends StateNotifier<User?> {
  final UserDao _userDao;

  CurrentUserNotifier(this._userDao) : super(null);

  Future<void> loadUser() async {
    state = await _userDao.getFirst();
  }

  Future<void> createUser({
    required String name,
    required String birthDate,
    required String pinHash,
  }) async {
    final now = DateTime.now().toIso8601String();
    final user = User(
      id: const Uuid().v4(),
      name: name,
      birthDate: birthDate,
      pinHash: pinHash,
      createdAt: now,
      updatedAt: now,
    );
    await _userDao.insert(user);
    state = user;
  }

  Future<void> updateLevels({
    int? languageLevel,
    int? socialLevel,
    int? cognitiveLevel,
  }) async {
    if (state == null) return;
    await _userDao.updateLevels(
      userId: state!.id,
      languageLevel: languageLevel,
      socialLevel: socialLevel,
      cognitiveLevel: cognitiveLevel,
    );
    state = state!.copyWith(
      languageLevel: languageLevel ?? state!.languageLevel,
      socialLevel: socialLevel ?? state!.socialLevel,
      cognitiveLevel: cognitiveLevel ?? state!.cognitiveLevel,
    );
  }

  Future<bool> verifyPin(String pinHash) async {
    if (state == null) return false;
    return await _userDao.verifyPin(state!.id, pinHash);
  }
}

// ========== 训练状态 ==========

class TrainingState {
  final String? module;
  final String? subModule;
  final int difficulty;
  final List<TrainingContent> questions;
  final int currentQuestionIndex;
  final int correctCount;
  final int totalCount;
  final DateTime? startTime;
  final bool isTraining;
  final bool isCompleted;
  final double? lastScore;
  final String? encouragement;

  const TrainingState({
    this.module,
    this.subModule,
    this.difficulty = 1,
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.correctCount = 0,
    this.totalCount = 0,
    this.startTime,
    this.isTraining = false,
    this.isCompleted = false,
    this.lastScore,
    this.encouragement,
  });

  TrainingState copyWith({
    String? module,
    String? subModule,
    int? difficulty,
    List<TrainingContent>? questions,
    int? currentQuestionIndex,
    int? correctCount,
    int? totalCount,
    DateTime? startTime,
    bool? isTraining,
    bool? isCompleted,
    double? lastScore,
    String? encouragement,
  }) {
    return TrainingState(
      module: module ?? this.module,
      subModule: subModule ?? this.subModule,
      difficulty: difficulty ?? this.difficulty,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      correctCount: correctCount ?? this.correctCount,
      totalCount: totalCount ?? this.totalCount,
      startTime: startTime ?? this.startTime,
      isTraining: isTraining ?? this.isTraining,
      isCompleted: isCompleted ?? this.isCompleted,
      lastScore: lastScore ?? this.lastScore,
      encouragement: encouragement ?? this.encouragement,
    );
  }

  TrainingContent? get currentQuestion {
    if (questions.isEmpty || currentQuestionIndex >= questions.length) return null;
    return questions[currentQuestionIndex];
  }

  double get progress {
    if (totalCount == 0) return 0;
    return currentQuestionIndex / totalCount;
  }
}

final trainingStateProvider = StateNotifierProvider<TrainingStateNotifier, TrainingState>((ref) {
  return TrainingStateNotifier(
    ref.read(trainingContentDaoProvider),
    ref.read(trainingRecordDaoProvider),
    ref.read(trainingEngineProvider),
  );
});

class TrainingStateNotifier extends StateNotifier<TrainingState> {
  final TrainingContentDao _contentDao;
  final TrainingRecordDao _recordDao;
  final TrainingEngine _engine;

  TrainingStateNotifier(this._contentDao, this._recordDao, this._engine)
      : super(const TrainingState());

  /// 开始一轮训练
  Future<void> startTraining({
    required String module,
    required String subModule,
    required int difficulty,
    int roundSize = 5,
  }) async {
    final questions = await _contentDao.getRandomByFilters(
      module: module,
      subModule: subModule,
      difficulty: difficulty,
      limit: roundSize,
    );

    if (questions.isEmpty) {
      state = state.copyWith(
        module: module,
        subModule: subModule,
        difficulty: difficulty,
        isTraining: false,
      );
      return;
    }

    state = TrainingState(
      module: module,
      subModule: subModule,
      difficulty: difficulty,
      questions: questions,
      currentQuestionIndex: 0,
      correctCount: 0,
      totalCount: questions.length,
      startTime: DateTime.now(),
      isTraining: true,
      isCompleted: false,
    );
  }

  /// 回答当前题目
  void answerQuestion(bool isCorrect) {
    if (!state.isTraining) return;

    final newCorrectCount =
        isCorrect ? state.correctCount + 1 : state.correctCount;
    final nextIndex = state.currentQuestionIndex + 1;
    final isCompleted = nextIndex >= state.totalCount;

    if (isCompleted) {
      final durationSec = state.startTime != null
          ? DateTime.now().difference(state.startTime!).inSeconds
          : 0;
      final score = _engine.calculateScore(
        correctCount: newCorrectCount,
        totalCount: state.totalCount,
        durationSec: durationSec,
      );
      final encouragement = _engine.getEncouragement(
        newCorrectCount / state.totalCount * 100,
      );

      state = state.copyWith(
        correctCount: newCorrectCount,
        currentQuestionIndex: nextIndex,
        isTraining: false,
        isCompleted: true,
        lastScore: score,
        encouragement: encouragement,
      );
    } else {
      state = state.copyWith(
        correctCount: newCorrectCount,
        currentQuestionIndex: nextIndex,
      );
    }
  }

  /// 保存训练记录
  Future<void> saveRecord(String userId) async {
    if (!state.isCompleted || state.module == null) return;

    final durationSec = state.startTime != null
        ? DateTime.now().difference(state.startTime!).inSeconds
        : 0;
    final accuracy = state.totalCount > 0
        ? state.correctCount / state.totalCount * 100
        : 0.0;

    final record = TrainingRecord(
      id: const Uuid().v4(),
      userId: userId,
      module: state.module!,
      subModule: state.subModule ?? '',
      contentId: state.currentQuestion?.id,
      difficulty: state.difficulty,
      score: state.lastScore ?? 0,
      accuracy: accuracy,
      durationSec: durationSec,
      attempts: state.totalCount,
      completedAt: DateTime.now().toIso8601String(),
      mood: accuracy >= 80
          ? AppConstants.moodHappy
          : accuracy >= 50
              ? AppConstants.moodNeutral
              : AppConstants.moodFrustrated,
    );

    await _recordDao.insert(record);
  }

  /// 重置训练状态
  void reset() {
    state = const TrainingState();
  }
}

// ========== 训练计划状态 ==========

final trainingPlansProvider =
    FutureProvider.family<List<TrainingPlan>, String>((ref, userId) async {
  final dao = ref.read(trainingPlanDaoProvider);
  return await dao.getByUser(userId);
});

// ========== 今日训练记录 ==========

final todayRecordsProvider =
    FutureProvider.family<List<TrainingRecord>, String>((ref, userId) async {
  final dao = ref.read(trainingRecordDaoProvider);
  return await dao.getTodayRecords(userId);
});

// ========== 今日训练时长 ==========

final todayDurationProvider =
    FutureProvider.family<int, String>((ref, userId) async {
  final dao = ref.read(trainingRecordDaoProvider);
  return await dao.getTodayTotalDuration(userId);
});

// ========== 每周准确率趋势 ==========

final weeklyAccuracyProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>(
        (ref, userId) async {
  final dao = ref.read(trainingRecordDaoProvider);
  return await dao.getWeeklyAccuracyTrend(userId);
});

// ========== 评估结果 ==========

final assessmentResultsProvider =
    FutureProvider.family<List<AssessmentResult>, String>(
        (ref, userId) async {
  final dao = ref.read(assessmentResultDaoProvider);
  return await dao.getByUser(userId);
});