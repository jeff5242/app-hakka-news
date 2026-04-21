import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    // TODO: 讀取 token、判斷登入狀態
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      // 暫時直接進入首頁 (訪客模式)
      context.go('/home/news');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '客',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.bold,
                color: AppColors.onPrimary,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '客新聞',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.onPrimary,
              ),
            ),
            Text(
              'HAKKA NEWS',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.onPrimary,
                letterSpacing: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
