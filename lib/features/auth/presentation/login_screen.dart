import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              const Spacer(flex: 3),
              // Brand Logo
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                ),
                child: const Center(
                  child: Text(
                    '客',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '客新聞',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              Text(
                'HAKKA NEWS',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      letterSpacing: 2,
                    ),
              ),
              const Spacer(flex: 2),
              // LINE Login Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: LINE Login
                  },
                  icon: const Icon(Icons.chat_bubble, size: 20),
                  label: const Text('Line 帳號登入'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.lineGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.button),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Google Login Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Google Login
                  },
                  icon: const Icon(Icons.g_mobiledata, size: 24),
                  label: const Text('Google 帳號登入'),
                ),
              ),
              const SizedBox(height: 24),
              // Guest mode
              TextButton(
                onPressed: () => context.go('/home/news'),
                child: const Text(
                  '先逛逛，稍後再登入',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              // Privacy notice
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  '登入即表示同意服務條款與隱私政策\n客家公共傳播基金會',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
