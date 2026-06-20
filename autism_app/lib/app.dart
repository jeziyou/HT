import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';

class AutismApp extends ConsumerWidget {
  const AutismApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '星星训练营',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      builder: (context, child) {
        // 全局字体缩放限制，防止系统大字体破坏儿童端布局
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.lerp(
              const TextScaler.linear(1.0),
              const TextScaler.linear(1.5),
              0.5,
            )!,
          ),
          child: child!,
        );
      },
    );
  }
}