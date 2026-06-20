import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('请先登录')),
      );
    }

    final todayRecords = ref.watch(todayRecordsProvider(user.id));
    final todayDuration = ref.watch(todayDurationProvider(user.id));
    final weeklyAccuracy = ref.watch(weeklyAccuracyProvider(user.id));

    return Scaffold(
      backgroundColor: AppColors.parentBg,
      appBar: AppBar(
        title: const Text('训练看板'),
        backgroundColor: AppColors.parentPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/parent/settings'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 用户信息卡片
            _buildUserCard(user),
            const SizedBox(height: 16),

            // 今日概览
            _buildTodayOverview(todayDuration, todayRecords),
            const SizedBox(height: 16),

            // 能力雷达图（占位）
            _buildAbilityRadar(user),
            const SizedBox(height: 16),

            // 准确率趋势
            _buildAccuracyTrend(weeklyAccuracy),
            const SizedBox(height: 16),

            // 快速入口
            _buildQuickActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parentCardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.parentPrimary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.child_care,
              size: 32,
              color: AppColors.parentPrimary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '月龄 ${user.ageInMonths} 个月',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // 综合等级
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primarySky.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text(
                  '综合',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                Text(
                  'Lv.${user.languageLevel}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primarySky,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayOverview(
    AsyncValue<int> todayDuration,
    AsyncValue<List<dynamic>> todayRecords,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parentCardBg,
        borderRadius: BorderRadius.circular(16),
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
          const Text(
            '今日概览',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatItem(
                '训练时长',
                todayDuration.when(
                  data: (seconds) => '${seconds ~/ 60} 分钟',
                  loading: () => '...',
                  error: (_, __) => '--',
                ),
                Icons.timer,
                AppColors.primaryCoral,
              ),
              const SizedBox(width: 12),
              _buildStatItem(
                '完成次数',
                todayRecords.when(
                  data: (records) => '${records.length} 次',
                  loading: () => '...',
                  error: (_, __) => '--',
                ),
                Icons.check_circle,
                AppColors.success,
              ),
              const SizedBox(width: 12),
              _buildStatItem(
                '今日评级',
                todayRecords.when(
                  data: (records) {
                    if (records.isEmpty) return '--';
                    final avg =
                        records.map((r) => r.accuracy).reduce((a, b) => a + b) /
                            records.length;
                    return avg >= 80 ? '优秀' : avg >= 60 ? '良好' : '加油';
                  },
                  loading: () => '...',
                  error: (_, __) => '--',
                ),
                Icons.emoji_events,
                AppColors.primarySunshine,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbilityRadar(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parentCardBg,
        borderRadius: BorderRadius.circular(16),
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
          const Text(
            '能力雷达',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: RadarChart(
              RadarChartData(
                radarShape: RadarShape.polygon,
                dataSets: [
                  RadarDataSet(
                    dataEntries: [
                      RadarEntry(value: user.languageLevel * 10),
                      RadarEntry(value: user.socialLevel * 10),
                      RadarEntry(value: user.cognitiveLevel * 10),
                    ],
                    fillColor: AppColors.parentPrimary.withOpacity(0.2),
                    borderColor: AppColors.parentPrimary,
                    borderWidth: 2,
                  ),
                ],
                getTitle: (index, _) {
                  switch (index) {
                    case 0:
                      return RadarChartTitle(text: '语言');
                    case 1:
                      return RadarChartTitle(text: '社交');
                    case 2:
                      return RadarChartTitle(text: '认知');
                    default:
                      return const RadarChartTitle(text: '');
                  }
                },
                titleTextStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tickCount: 5,
                ticksTextStyle: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textHint,
                ),
                tickBorderData: const BorderSide(color: AppColors.divider),
                gridBorderData: const BorderSide(color: AppColors.divider),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLevelBadge(
                  '语言', user.languageLevel, AppColors.languageColor),
              _buildLevelBadge(
                  '社交', user.socialLevel, AppColors.socialColor),
              _buildLevelBadge(
                  '认知', user.cognitiveLevel, AppColors.cognitiveColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLevelBadge(String label, int level, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          Text(
            'Lv.$level',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccuracyTrend(
      AsyncValue<List<Map<String, dynamic>>> weeklyAccuracy) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.parentCardBg,
        borderRadius: BorderRadius.circular(16),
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
          const Text(
            '7 日正确率趋势',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: weeklyAccuracy.when(
              data: (data) {
                if (data.isEmpty) {
                  return const Center(
                    child: Text(
                      '暂无数据，开始训练吧',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  );
                }

                // 按日期聚合
                final dateMap = <String, List<double>>{};
                for (final row in data) {
                  final date = row['date'] as String;
                  final acc = (row['avg_accuracy'] as num).toDouble();
                  dateMap.putIfAbsent(date, () => []).add(acc);
                }

                final entries = dateMap.entries.toList();
                final spots = entries.asMap().entries.map((e) {
                  final avgs = e.value.value;
                  final avg =
                      avgs.reduce((a, b) => a + b) / avgs.length;
                  return FlSpot(e.key.toDouble(), avg);
                }).toList();

                if (spots.isEmpty) {
                  return const Center(
                    child: Text('暂无数据'),
                  );
                }

                return LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 20,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: AppColors.divider,
                        strokeWidth: 0.5,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              '${value.toInt()}%',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textHint,
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            if (entries.length <= value.toInt()) {
                              return const SizedBox.shrink();
                            }
                            final dateStr =
                                entries[value.toInt()].key;
                            final date =
                                DateTime.tryParse(dateStr);
                            if (date == null) {
                              return const SizedBox.shrink();
                            }
                            return Text(
                              DateFormat('MM/dd').format(date),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textHint,
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    minY: 0,
                    maxY: 100,
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: AppColors.parentPrimary,
                        barWidth: 3,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, _, __, ___) =>
                              FlDotCirclePainter(
                            radius: 4,
                            color: AppColors.parentPrimary,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.parentPrimary.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (_, __) => const Center(
                child: Text('加载失败'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildActionCard(
            context,
            icon: Icons.calendar_today,
            label: '训练计划',
            color: AppColors.languageColor,
            onTap: () => context.push('/parent/plan'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            context,
            icon: Icons.bar_chart,
            label: '详细报告',
            color: AppColors.socialColor,
            onTap: () {},
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionCard(
            context,
            icon: Icons.school,
            label: '家长指导',
            color: AppColors.cognitiveColor,
            onTap: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.parentCardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}