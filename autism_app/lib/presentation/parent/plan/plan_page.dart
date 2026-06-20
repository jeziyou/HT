import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/training_plan.dart';

class PlanPage extends ConsumerStatefulWidget {
  const PlanPage({super.key});

  @override
  ConsumerState<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends ConsumerState<PlanPage> {
  final _moduleColors = {
    AppConstants.moduleLanguage: AppColors.languageColor,
    AppConstants.moduleSocial: AppColors.socialColor,
    AppConstants.moduleCognitive: AppColors.cognitiveColor,
  };

  static const _dayNames = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(body: Center(child: Text('请先登录')));
    }

    final plansAsync = ref.watch(trainingPlansProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.parentBg,
      appBar: AppBar(
        title: const Text('训练计划'),
        backgroundColor: AppColors.parentPrimary,
      ),
      body: plansAsync.when(
        data: (plans) => _buildPlanList(plans, user),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.parentPrimary,
        onPressed: () => _showAddDialog(user),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPlanList(List<TrainingPlan> plans, dynamic user) {
    if (plans.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            const Text(
              '还没有训练计划',
              style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            const Text(
              '点击右下角添加',
              style: TextStyle(fontSize: 14, color: AppColors.textHint),
            ),
          ],
        ),
      );
    }

    // 按星期几分组
    final grouped = <int, List<TrainingPlan>>{};
    for (final plan in plans) {
      grouped.putIfAbsent(plan.dayOfWeek, () => []).add(plan);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (int day = 0; day < 7; day++)
          _buildDaySection(day, grouped[day] ?? []),
      ],
    );
  }

  Widget _buildDaySection(int day, List<TrainingPlan> plans) {
    final today = DateTime.now().weekday % 7; // 0=周日
    final isToday = day == today;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.parentCardBg,
        borderRadius: BorderRadius.circular(16),
        border: isToday
            ? Border.all(color: AppColors.parentPrimary, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isToday
                      ? AppColors.parentPrimary
                      : AppColors.parentPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _dayNames[day],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isToday ? Colors.white : AppColors.parentPrimary,
                  ),
                ),
              ),
              if (isToday) ...[
                const SizedBox(width: 8),
                const Text(
                  '今天',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.parentPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (plans.isEmpty)
            const Text(
              '休息日',
              style: TextStyle(color: AppColors.textHint, fontSize: 14),
            )
          else
            ...plans.map((plan) => _buildPlanItem(plan)),
        ],
      ),
    );
  }

  Widget _buildPlanItem(TrainingPlan plan) {
    final color = _moduleColors[plan.module] ?? AppColors.parentPrimary;
    final moduleName =
        AppConstants.moduleNames[plan.module] ?? plan.module;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: plan.isActive ? color.withOpacity(0.3) : AppColors.divider,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: plan.isActive ? color : AppColors.textHint,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              moduleName,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: plan.isActive
                    ? AppColors.textPrimary
                    : AppColors.textHint,
              ),
            ),
          ),
          Text(
            '${plan.durationMin} 分钟',
            style: TextStyle(
              fontSize: 13,
              color: plan.isActive
                  ? AppColors.textSecondary
                  : AppColors.textHint,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              ref.read(trainingPlanDaoProvider).toggleActive(
                    plan.id,
                    !plan.isActive,
                  );
              ref.invalidate(trainingPlansProvider(plan.userId));
            },
            child: Icon(
              plan.isActive ? Icons.toggle_on : Icons.toggle_off,
              color: plan.isActive ? color : AppColors.textHint,
              size: 28,
            ),
          ),
          GestureDetector(
            onTap: () {
              ref.read(trainingPlanDaoProvider).delete(plan.id);
              ref.invalidate(trainingPlansProvider(plan.userId));
            },
            child: const Icon(
              Icons.delete_outline,
              color: AppColors.textHint,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(dynamic user) {
    int selectedDay = DateTime.now().weekday % 7;
    String selectedModule = AppConstants.moduleLanguage;
    int duration = 10;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('添加训练计划'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 星期选择
                  DropdownButtonFormField<int>(
                    value: selectedDay,
                    decoration: const InputDecoration(labelText: '星期'),
                    items: List.generate(7, (i) {
                      return DropdownMenuItem(
                        value: i,
                        child: Text(_dayNames[i]),
                      );
                    }),
                    onChanged: (v) => setDialogState(() => selectedDay = v!),
                  ),
                  const SizedBox(height: 12),
                  // 模块选择
                  DropdownButtonFormField<String>(
                    value: selectedModule,
                    decoration: const InputDecoration(labelText: '训练模块'),
                    items: AppConstants.moduleNames.entries.map((e) {
                      return DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value),
                      );
                    }).toList(),
                    onChanged: (v) =>
                        setDialogState(() => selectedModule = v!),
                  ),
                  const SizedBox(height: 12),
                  // 时长选择
                  DropdownButtonFormField<int>(
                    value: duration,
                    decoration: const InputDecoration(labelText: '时长（分钟）'),
                    items: [5, 10, 15, 20, 25, 30].map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Text('$d 分钟'),
                      );
                    }).toList(),
                    onChanged: (v) => setDialogState(() => duration = v!),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final plan = TrainingPlan(
                      id: const Uuid().v4(),
                      userId: user.id,
                      dayOfWeek: selectedDay,
                      module: selectedModule,
                      durationMin: duration,
                    );
                    await ref.read(trainingPlanDaoProvider).insert(plan);
                    ref.invalidate(trainingPlansProvider(user.id));
                    Navigator.pop(ctx);
                  },
                  child: const Text('添加'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}