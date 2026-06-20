import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../../../core/theme/app_colors.dart';
import '../../../core/providers/app_providers.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _pinController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSetup = false; // 是否首次设置
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _checkSetup());
  }

  Future<void> _checkSetup() async {
    final user = await ref.read(userDaoProvider).getFirst();
    setState(() {
      _isSetup = user != null;
      _isLoading = false;
    });
  }

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  Future<void> _onSubmit() async {
    final pin = _pinController.text.trim();
    if (pin.length < 4) {
      setState(() => _error = 'PIN 码至少 4 位');
      return;
    }

    setState(() => _error = null);
    final pinHash = _hashPin(pin);

    if (_isSetup) {
      // 验证 PIN
      final user = await ref.read(userDaoProvider).getFirst();
      if (user != null && user.pinHash == pinHash) {
        ref.read(currentUserProvider.notifier).loadUser();
        if (mounted) context.go('/parent/dashboard');
      } else {
        setState(() => _error = 'PIN 码不正确');
      }
    } else {
      // 创建用户
      final name = _nameController.text.trim();
      if (name.isEmpty) {
        setState(() => _error = '请输入孩子昵称');
        return;
      }
      if (name.length > 20) {
        setState(() => _error = '昵称不能超过 20 个字');
        return;
      }

      await ref.read(currentUserProvider.notifier).createUser(
            name: name,
            birthDate: DateTime.now().toIso8601String().substring(0, 10),
            pinHash: pinHash,
          );
      if (mounted) context.go('/parent/dashboard');
    }
  }

  @override
  void dispose() {
    _pinController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.parentBg,
      appBar: AppBar(
        title: Text(_isSetup ? '家长验证' : '初始设置'),
        backgroundColor: AppColors.parentPrimary,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 图标
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.parentPrimary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.shield,
                    size: 40,
                    color: AppColors.parentPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _isSetup ? '请输入 PIN 码' : '设置家长 PIN 码',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '用于保护设置和训练数据',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 32),

                // 首次设置：昵称输入
                if (!_isSetup) ...[
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: '孩子昵称',
                      hintText: '例如：小宝',
                      prefixIcon: const Icon(Icons.child_care),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                ],

                // PIN 输入
                TextField(
                  controller: _pinController,
                  obscureText: true,
                  maxLength: 6,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'PIN 码',
                    hintText: '4-6 位数字',
                    prefixIcon: const Icon(Icons.lock),
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: (_) => _onSubmit(),
                ),

                // 错误提示
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 14,
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // 提交按钮
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.parentPrimary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isSetup ? '验证' : '创建账户',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // 返回
                TextButton(
                  onPressed: () => context.pop(),
                  child: const Text('返回首页'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}