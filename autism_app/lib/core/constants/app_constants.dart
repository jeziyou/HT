/// 应用全局常量
class AppConstants {
  AppConstants._();

  // 训练相关
  static const int maxDifficulty = 10;
  static const int minDifficulty = 1;
  static const int trainingRoundMinutes = 5; // 每轮训练时长
  static const int minTouchArea = 60; // 最小触控区域 dp
  static const int maxDailyTrainingMinutes = 30; // 默认每日训练时长上限

  // 难度自适应
  static const double advanceThreshold = 80.0; // 升级阈值 (%)
  static const double retreatThreshold = 50.0; // 降级阈值 (%)
  static const int advanceStreakCount = 3; // 连续达标次数
  static const int retreatStreakCount = 2; // 连续不达标次数
  static const int perfectStreakForBoost = 5; // 连续满分加速升级
  static const int frustrationStreak = 3; // 连续挫折情绪保护
  static const int recentRecordsWindow = 5; // 最近 N 条记录窗口

  // 数据库
  static const String dbName = 'autism_training.db';
  static const int dbVersion = 1;

  // 模块标识
  static const String moduleLanguage = 'language';
  static const String moduleSocial = 'social';
  static const String moduleCognitive = 'cognitive';

  // 子模块标识
  static const String subPronunciation = 'pronunciation';
  static const String subVocabulary = 'vocabulary';
  static const String subSentence = 'sentence';
  static const String subDialogue = 'dialogue';
  static const String subEmotion = 'emotion';
  static const String subEyeContact = 'eye_contact';
  static const String subSocialStory = 'social_story';
  static const String subRolePlay = 'role_play';
  static const String subAttention = 'attention';
  static const String subLogic = 'logic';
  static const String subMemory = 'memory';
  static const String subExecutive = 'executive';

  // 情绪标记
  static const String moodHappy = 'happy';
  static const String moodNeutral = 'neutral';
  static const String moodFrustrated = 'frustrated';

  static const Map<String, String> moduleNames = {
    moduleLanguage: '语言沟通',
    moduleSocial: '社交技能',
    moduleCognitive: '认知能力',
  };

  static const Map<String, String> subModuleNames = {
    subPronunciation: '发音练习',
    subVocabulary: '词汇学习',
    subSentence: '句子构建',
    subDialogue: '对话模拟',
    subEmotion: '情绪识别',
    subEyeContact: '眼神训练',
    subSocialStory: '社交故事',
    subRolePlay: '角色扮演',
    subAttention: '注意力训练',
    subLogic: '逻辑思维',
    subMemory: '工作记忆',
    subExecutive: '执行功能',
  };
}