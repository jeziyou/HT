import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/app_providers.dart';
import '../../../data/models/training_content.dart';

class TrainingPage extends ConsumerStatefulWidget {
  final String module;
  final String subModule;
  final int difficulty;

  const TrainingPage({
    super.key,
    required this.module,
    required this.subModule,
    this.difficulty = 1,
  });

  @override
  ConsumerState<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends ConsumerState<TrainingPage>
    with TickerProviderStateMixin {
  late AnimationController _starController;
  late Animation<double> _starAnimation;
  int? _selectedOption;
  bool _showFeedback = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _starAnimation = CurvedAnimation(
      parent: _starController,
      curve: Curves.elasticOut,
    );

    Future.microtask(() => _startTraining());
  }

  Future<void> _startTraining() async {
    await ref.read(trainingStateProvider.notifier).startTraining(
          module: widget.module,
          subModule: widget.subModule,
          difficulty: widget.difficulty,
        );
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  void _onOptionSelected(int index) {
    if (_showFeedback) return;

    final state = ref.read(trainingStateProvider);
    final question = state.currentQuestion;
    if (question == null) return;

    final data = jsonDecode(question.contentData) as Map<String, dynamic>;
    final correctAnswer = data['answer'] as int;

    setState(() {
      _selectedOption = index;
      _showFeedback = true;
      _isCorrect = index == correctAnswer;
    });

    if (_isCorrect) {
      _starController.forward(from: 0);
    }

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      ref.read(trainingStateProvider.notifier).answerQuestion(_isCorrect);
      setState(() {
        _selectedOption = null;
        _showFeedback = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final trainingState = ref.watch(trainingStateProvider);

    return Scaffold(
      backgroundColor: AppColors.childBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textSecondary),
          iconSize: 28,
          onPressed: () {
            ref.read(trainingStateProvider.notifier).reset();
            context.pop();
          },
        ),
        title: trainingState.isTraining ? _buildProgressBar() : null,
      ),
      body: SafeArea(
        child: trainingState.isCompleted
            ? _buildCompletionView(trainingState)
            : trainingState.isTraining
                ? _buildQuestionView(trainingState)
                : _buildLoadingView(),
      ),
    );
  }

  Widget _buildProgressBar() {
    final state = ref.watch(trainingStateProvider);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: state.progress,
            minHeight: 8,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation(AppColors.primarySky),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${state.currentQuestionIndex + 1} / ${state.totalCount}',
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionView(dynamic state) {
    final question = state.currentQuestion;
    if (question == null) return _buildLoadingView();

    final data = jsonDecode(question.contentData) as Map<String, dynamic>;
    final questionText = data['question'] as String;
    final options = List<String>.from(data['options'] as List);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(flex: 1),
          // 问题文字
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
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
            child: Text(
              questionText,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const Spacer(flex: 2),
          // 选项网格
          Expanded(
            flex: 5,
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.2,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(options.length, (index) {
                return _buildOptionCard(
                  options[index],
                  index,
                  data,
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard(String text, int index, Map<String, dynamic> data) {
    final correctAnswer = data['answer'] as int;
    Color bgColor = Colors.white;
    Color borderColor = AppColors.divider;
    Widget? overlay;

    if (_showFeedback && _selectedOption == index) {
      if (_isCorrect) {
        bgColor = AppColors.success.withOpacity(0.15);
        borderColor = AppColors.success;
      } else {
        bgColor = AppColors.error.withOpacity(0.15);
        borderColor = AppColors.error;
      }
    }

    if (_showFeedback && index == correctAnswer && !_isCorrect) {
      borderColor = AppColors.success;
      overlay = const Positioned(
        top: 8,
        right: 8,
        child: Icon(Icons.check_circle, color: AppColors.success, size: 28),
      );
    }

    return GestureDetector(
      onTap: () => _onOptionSelected(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: borderColor.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildOptionIcon(index),
                    const SizedBox(height: 8),
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            if (overlay != null) overlay!,
          ],
        ),
      ),
    );
  }

  Widget _buildOptionIcon(int index) {
    final icons = [
      Icons.circle,
      Icons.square,
      Icons.star,
      Icons.favorite,
    ];
    final colors = [
      AppColors.primaryCoral,
      AppColors.primarySky,
      AppColors.primarySunshine,
      AppColors.primaryLavender,
    ];

    return Icon(
      icons[index % icons.length],
      size: 36,
      color: colors[index % colors.length],
    );
  }

  Widget _buildCompletionView(dynamic state) {
    final stars = ref.read(trainingStateProvider.notifier).getStars(
          state.correctCount / state.totalCount * 100,
        );
    final user = ref.watch(currentUserProvider);

    // 保存记录
    if (user != null) {
      Future.microtask(() {
        ref.read(trainingStateProvider.notifier).saveRecord(user.id);
      });
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _starAnimation,
              child: Icon(
                Icons.star,
                size: 100,
                color: AppColors.primarySunshine,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              state.encouragement ?? '太棒了！',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    index < stars ? Icons.star : Icons.star_border,
                    size: 48,
                    color: AppColors.primarySunshine,
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            Text(
              '正确 ${state.correctCount} / ${state.totalCount}',
              style: const TextStyle(
                fontSize: 20,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '得分 ${state.lastScore?.toStringAsFixed(0) ?? '0'}',
              style: const TextStyle(
                fontSize: 18,
                color: AppColors.primarySky,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 220,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(trainingStateProvider.notifier).reset();
                  _startTraining();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryCoral,
                  foregroundColor: Colors.white,
                ),
                child: const Text('再来一次', style: TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 220,
              height: 56,
              child: OutlinedButton(
                onPressed: () {
                  ref.read(trainingStateProvider.notifier).reset();
                  context.pop();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.divider),
                ),
                child: const Text('返回首页', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primarySky),
          SizedBox(height: 16),
          Text(
            '准备中...',
            style: TextStyle(
              fontSize: 20,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}