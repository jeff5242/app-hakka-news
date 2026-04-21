import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/auth/providers/auth_state.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('更多')),
      body: ListView(
        children: [
          // User info section
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: _UserInfoSection(authState: authState),
          ),
          const Divider(),

          // Features
          const _SectionTitle(title: '功能'),
          ListTile(
            leading: const Icon(Icons.bookmark_outline),
            title: const Text('我的收藏'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () => context.push('/more/bookmarks'),
          ),
          ListTile(
            leading: const Icon(Icons.headphones_outlined),
            title: const Text('AI 客語朗讀'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () => context.push('/more/tts-history'),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text('贊助我們'),
            trailing: const Icon(Icons.open_in_new, size: 18),
            onTap: () =>
                launchUrl(Uri.parse('https://donaten.hpcf.tw')),
          ),
          const Divider(),

          // Settings
          const _SectionTitle(title: '設定'),
          ListTile(
            leading: const Icon(Icons.notifications_none),
            title: const Text('推播通知設定'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () => context.push('/more/push-settings'),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('一般設定'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () => context.push('/more/general-settings'),
          ),
          const Divider(),

          // About
          const _SectionTitle(title: '關於'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('關於客新聞'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () => context.push('/more/about'),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('服務條款'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.shield_outlined),
            title: const Text('隱私政策'),
            trailing: const Icon(Icons.chevron_right, size: 20),
            onTap: () {},
          ),

          // Logout
          if (authState.isAuthenticated) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: const Text(
                '登出',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('確認登出'),
                    content: const Text('確定要登出嗎？'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('取消'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                        child: const Text('登出'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  ref.read(authProvider.notifier).logout();
                }
              },
            ),
          ],

          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _UserInfoSection extends StatelessWidget {
  const _UserInfoSection({required this.authState});

  final AuthState authState;

  @override
  Widget build(BuildContext context) {
    if (!authState.isAuthenticated) {
      return Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, color: Colors.grey),
          ),
          const SizedBox(width: AppSpacing.md),
          const Text('尚未登入', style: TextStyle(fontSize: 15)),
        ],
      );
    }

    final user = authState.user;
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: Text(
            user?.nickname.isNotEmpty == true
                ? user!.nickname[0]
                : '客',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              user?.nickname ?? '客家使用者',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Row(
              children: [
                Icon(
                  user?.provider == 'line'
                      ? Icons.chat_bubble
                      : Icons.g_mobiledata,
                  size: 14,
                  color: Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Text(
                  user?.provider == 'line' ? 'LINE 登入' : 'Google 登入',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[500],
        ),
      ),
    );
  }
}
