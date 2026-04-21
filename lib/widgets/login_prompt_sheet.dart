import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../features/auth/providers/auth_provider.dart';

/// Bottom sheet shown when a guest tries to access a protected feature.
///
/// Usage:
/// ```dart
/// LoginPromptSheet.show(context, ref, feature: '收藏文章');
/// ```
class LoginPromptSheet extends ConsumerWidget {
  const LoginPromptSheet({
    super.key,
    required this.feature,
  });

  /// Description of the feature requiring login, e.g. "收藏文章", "參與投票".
  final String feature;

  /// Shows the login prompt bottom sheet.
  /// Returns true if user successfully logged in.
  static Future<bool> show(
    BuildContext context,
    WidgetRef ref, {
    required String feature,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.bottomSheet),
        ),
      ),
      builder: (_) => LoginPromptSheet(feature: feature),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '登入後即可$feature',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          // LINE Login
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () async {
                await ref.read(authProvider.notifier).loginWithLine();
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                }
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
          const SizedBox(height: AppSpacing.sm),
          // Google Login
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authProvider.notifier).loginWithGoogle();
                if (context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
              icon: const Icon(Icons.g_mobiledata, size: 24),
              label: const Text('Google 帳號登入'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
