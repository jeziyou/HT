import 'package:flutter/material.dart';

/// 应用全局颜色常量
class AppColors {
  AppColors._();

  // 儿童端主色调 — 鲜艳但不刺眼
  static const Color primaryCoral = Color(0xFFFF6B6B);
  static const Color primarySky = Color(0xFF4ECDC4);
  static const Color primarySunshine = Color(0xFFFFE66D);
  static const Color primaryLavender = Color(0xFFA78BFA);

  // 儿童端背景
  static const Color childBg = Color(0xFFFFF8F0);
  static const Color childCardBg = Color(0xFFFFFFFF);

  // 家长端主色调 — 沉稳专业
  static const Color parentPrimary = Color(0xFF2D5A8E);
  static const Color parentSecondary = Color(0xFF4A90D9);
  static const Color parentBg = Color(0xFFF5F7FA);
  static const Color parentCardBg = Color(0xFFFFFFFF);

  // 语义色
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);

  // 中性色
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textHint = Color(0xFFB2BEC3);
  static const Color divider = Color(0xFFE0E0E0);

  // 模块色
  static const Color languageColor = Color(0xFF6C5CE7);
  static const Color socialColor = Color(0xFFFD79A8);
  static const Color cognitiveColor = Color(0xFF00B894);
}