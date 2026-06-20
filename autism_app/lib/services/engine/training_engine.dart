import 'dart:math';
import '../../core/constants/app_constants.dart';
import '../../data/models/training_record.dart';
import '../../data/dao/training_record_dao.dart';

/// 训练引擎 — 负责题目生成、难度自适应、反馈逻辑
class TrainingEngine {
  final TrainingRecordDao _recordDao = TrainingRecordDao();

  /// 难度自适应算法
  /// 根据最近 N 条训练记录调整难度
  Future<int> adaptDifficulty({
    required String userId,
    required String module,
    required String subModule,
    required int currentDifficulty,
  }) async {
    final recentRecords = await _recordDao.getRecentBySubModule(
      userId: userId,
      module: module,
      subModule: subModule,
      limit: AppConstants.recentRecordsWindow,
    );

    if (recentRecords.isEmpty) return currentDifficulty;

    final avgAccuracy =
        recentRecords.map((r) => r.accuracy).reduce((a, b) => a + b) /
            recentRecords.length;

    int newDifficulty = currentDifficulty;

    // 连续满分加速升级
    if (recentRecords.length >= AppConstants.perfectStreakForBoost &&
        recentRecords
            .take(AppConstants.perfectStreakForBoost)
            .every((r) => r.accuracy >= 100)) {
      newDifficulty = min(currentDifficulty + 2, AppConstants.maxDifficulty);
    }
    // 正常升级
    else if (recentRecords.length >= AppConstants.advanceStreakCount &&
        avgAccuracy >= AppConstants.advanceThreshold) {
      newDifficulty = min(currentDifficulty + 1, AppConstants.maxDifficulty);
    }
    // 降级
    else if (recentRecords.length >= AppConstants.retreatStreakCount &&
        avgAccuracy < AppConstants.retreatThreshold) {
      newDifficulty = max(currentDifficulty - 1, AppConstants.minDifficulty);
    }

    // 情绪保护：连续挫折则降级
    final frustrationCount = recentRecords
        .take(AppConstants.frustrationStreak)
        .where((r) => r.mood == AppConstants.moodFrustrated)
        .length;
    if (frustrationCount >= AppConstants.frustrationStreak) {
      newDifficulty = max(currentDifficulty - 1, AppConstants.minDifficulty);
    }

    return newDifficulty;
  }

  /// 计算得分（0-100）
  double calculateScore({
    required int correctCount,
    required int totalCount,
    required int durationSec,
    int expectedDurationSec = 180,
  }) {
    if (totalCount == 0) return 0;

    final accuracy = correctCount / totalCount;
    // 时间奖励：完成越快，分越高（最多加 10%）
    final timeBonus = durationSec < expectedDurationSec
        ? (1 - durationSec / expectedDurationSec) * 0.1
        : 0.0;

    return min((accuracy * 100) * (1 + timeBonus), 100);
  }

  /// 生成下一轮题目索引
  List<int> generateQuestionIndices({
    required int totalQuestions,
    required int roundSize,
    int seed = 0,
  }) {
    final random = Random(seed == 0 ? DateTime.now().millisecondsSinceEpoch : seed);
    final indices = List.generate(totalQuestions, (i) => i);
    indices.shuffle(random);
    return indices.take(min(roundSize, totalQuestions)).toList();
  }

  /// 获取鼓励语
  String getEncouragement(double accuracy) {
    if (accuracy >= 100) return '太棒了！全部正确！';
    if (accuracy >= 80) return '做得很好！继续加油！';
    if (accuracy >= 60) return '不错哦！再试一次！';
    if (accuracy >= 40) return '加油！你可以的！';
    return '没关系，我们慢慢来！';
  }

  /// 获取星级评价（1-3 星）
  int getStars(double accuracy) {
    if (accuracy >= 90) return 3;
    if (accuracy >= 60) return 2;
    return 1;
  }
}