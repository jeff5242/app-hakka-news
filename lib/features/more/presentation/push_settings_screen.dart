import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../providers/push_settings_provider.dart';

class PushSettingsScreen extends ConsumerWidget {
  const PushSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(pushSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('推播通知設定')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('頭條新聞'),
            subtitle: const Text('重要新聞即時通知'),
            value: settings.breakingNews,
            onChanged: (v) =>
                ref.read(pushSettingsProvider.notifier).setBreakingNews(v),
          ),
          SwitchListTile(
            title: const Text('新投票議題'),
            subtitle: const Text('新的議題投票上架時通知'),
            value: settings.newPoll,
            onChanged: (v) =>
                ref.read(pushSettingsProvider.notifier).setNewPoll(v),
          ),
          SwitchListTile(
            title: const Text('新節目上架'),
            subtitle: const Text('講客廣播新節目通知'),
            value: settings.newProgram,
            onChanged: (v) =>
                ref.read(pushSettingsProvider.notifier).setNewProgram(v),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              '你可以隨時在系統設定中關閉所有通知',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ),
        ],
      ),
    );
  }
}
