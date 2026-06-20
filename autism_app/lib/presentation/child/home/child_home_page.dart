import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';

class ChildHomePage extends ConsumerStatefulWidget {
  const ChildHomePage({super.key});

  @override
  ConsumerState<ChildHomePage> createState() => _ChildHomePageState();
}

class _ChildHomePageState extends ConsumerState<ChildHomePage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(currentUserProvider.notifier).loadUser());
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final colors = [
      AppColors.languageColor,
      AppColors.socialColor,
      AppColors.cognitiveColor,
    ];

    if (user == null) {
      return _buildWelcomeScreen();
    }

    return Scaffold(
      backgroundColor: AppColors.childBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          '你好，${user.name}！',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: AppColors.textSecondary),
            iconSize: 32,
            onPressed: () => context.push('/parent/auth'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 每日训练进度
              _buildDailyProgress(user.id),
              const SizedBox(height: 24),
              // 训练模块卡片
              const Text(
                '今天想练什么？',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    _buildModuleCard(
                      context,
                      icon: Icons.record_voice_over,
                      title: '语言沟通',
                      subtitle: '发音练习 · 词汇学习',
                      color: colors[0],
                      module: AppConstants.moduleLanguage,
                      subModules: const [
                        (AppConstants.subPronunciation, '发音练习', Icons.mic),
                        (AppConstants.subVocabulary, '词汇学习', Icons.book),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildModuleCard(
                      context,
                      icon: Icons.people_alt,
                      title: '社交技能',
                      subtitle: '情绪识别 · 社交故事',
                      color: colors[1],
                      module: AppConstants.moduleSocial,
                      subModules: const [
                        (AppConstants.subEmotion, '情绪识别', Icons.emoji_emotions),
                        (AppConstants.subSocialStory, '社交故事', Icons.auto_stories),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildModuleCard(
                      context,
                      icon: Icons.psychology,
                      title: '认知能力',
                      subtitle: '注意力 · 逻辑思维',
                      color: colors[2],
                      module: AppConstants.moduleCognitive,
                      subModules: const [
                        (AppConstants.subAttention, '注意力训练', Icons.visibility),
                        (AppConstants.subLogic, '逻辑思维', Icons.extension),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeScreen() {
    return Scaffold(
      backgroundColor: AppColors.childBg,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.star,
                size: 80,
                color: AppColors.primarySunshine,
              ),
              const SizedBox(height: 24),
              const Text(
                '欢迎来到星星训练营',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                '请家长先完成设置',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => context.push('/parent/auth'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryCoral,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('家长入口', style: TextStyle(fontSize: 20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyProgress(String userId) {
    final todayDuration = ref.watch(todayDurationProvider(userId));
    final user = ref.watch(currentUserProvider)!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryCoral.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.timer, size: 40, color: AppColors.primaryCoral),
          const SizedBox(width: 16),
          Expanded(
            child: todayDuration.when(
              data: (seconds) {
                final minutes = seconds ~/ 60;
                final progress = minutes / user.dailyLimitMin;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '今日训练 $minutes / ${user.dailyLimitMin} 分钟',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress > 1 ? 1 : progress,
                        minHeight: 8,
                        backgroundColor: AppColors.divider,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress >= 1
                              ? AppColors.warning
                              : AppColors.primarySky,
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox(
                height: 20,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (_, __) => const Text('加载中...'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String module,
    required List<(String, String, IconData)> subModules,
  }) {
    final user = ref.watch(currentUserProvider);
    final difficulty = module == AppConstants.moduleLanguage
        ? user?.languageLevel ?? 1
        : module == AppConstants.moduleSocial
            ? user?.socialLevel ?? 1
            : user?.cognitiveLevel ?? 1;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 模块头部
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Lv.$difficulty',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 子模块按钮
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Row(
              children: subModules.map((sub) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: sub == subModules.last ? 0 : 8,
                    ),
                    child: SizedBox(
                      height: 72,
                      child: ElevatedButton(
                        onPressed: () {
                          context.push(
                            '/child/training',
                            extra: {
                              'module': module,
                              'subModule': sub.$1,
                              'difficulty': difficulty,
                            },
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color.withOpacity(0.1),
                          foregroundColor: color,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(sub.$3, size: 24),
                            const SizedBox(height: 4),
                            Text(
                              sub.$2,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}