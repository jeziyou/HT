import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/app_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: Text('请先登录')));
    }

    return Scaffold(
      backgroundColor: AppColors.parentBg,
      appBar: AppBar(
        title: const Text('设置'),
        backgroundColor: AppColors.parentPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 孩子信息
          _buildSectionTitle('孩子信息'),
          _buildInfoTile('昵称', user.name),
          _buildInfoTile('月龄', '${user.ageInMonths} 个月'),
          _buildInfoTile('每日训练上限', '${user.dailyLimitMin} 分钟'),

          const SizedBox(height: 16),

          // 能力等级
          _buildSectionTitle('能力等级'),
          _buildSliderTile(
            '语言沟通',
            user.languageLevel,
            AppColors.languageColor,
            (value) {
              ref.read(currentUserProvider.notifier).updateLevels(
                    languageLevel: value.round(),
                  );
            },
          ),
          _buildSliderTile(
            '社交技能',
            user.socialLevel,
            AppColors.socialColor,
            (value) {
              ref.read(currentUserProvider.notifier).updateLevels(
                    socialLevel: value.round(),
                  );
            },
          ),
          _buildSliderTile(
            '认知能力',
            user.cognitiveLevel,
            AppColors.cognitiveColor,
            (value) {
              ref.read(currentUserProvider.notifier).updateLevels(
                    cognitiveLevel: value.round(),
                  );
            },
          ),

          const SizedBox(height: 16),

          // 其他
          _buildSectionTitle('其他'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('关于'),
            subtitle: const Text('星星训练营 v1.0.0'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            tileColor: AppColors.parentCardBg,
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('免责声明'),
            subtitle: const Text('本软件为辅助训练工具'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            tileColor: AppColors.parentCardBg,
          ),
          const SizedBox(height: 24),

          // 退出按钮
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () {
                ref.read(currentUserProvider.notifier).state = null;
                context.go('/');
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('退出登录'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.parentCardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderTile(
    String label,
    int level,
    Color color,
    ValueChanged<double> onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.parentCardBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'Lv.$level',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          Slider(
            value: level.toDouble(),
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: color,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}