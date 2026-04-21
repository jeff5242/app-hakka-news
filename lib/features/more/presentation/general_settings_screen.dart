import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_spacing.dart';
import '../providers/settings_provider.dart';

class GeneralSettingsScreen extends ConsumerWidget {
  const GeneralSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('一般設定')),
      body: ListView(
        children: [
          // Text scale
          ListTile(
            title: const Text('文字大小'),
            subtitle: Text(_scaleLabel(settings.textScale)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SegmentedButton<double>(
              segments: const [
                ButtonSegment(value: 0.85, label: Text('小')),
                ButtonSegment(value: 1.0, label: Text('標準')),
                ButtonSegment(value: 1.15, label: Text('大')),
                ButtonSegment(value: 1.3, label: Text('特大')),
              ],
              selected: {settings.textScale},
              onSelectionChanged: (selected) {
                ref
                    .read(settingsProvider.notifier)
                    .setTextScale(selected.first);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),

          // Theme mode
          ListTile(
            title: const Text('外觀模式'),
            subtitle: Text(_themeModeLabel(settings.themeMode)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('系統'),
                  icon: Icon(Icons.settings_suggest, size: 18),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('淺色'),
                  icon: Icon(Icons.light_mode, size: 18),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('深色'),
                  icon: Icon(Icons.dark_mode, size: 18),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selected) {
                ref
                    .read(settingsProvider.notifier)
                    .setThemeMode(selected.first);
              },
            ),
          ),
        ],
      ),
    );
  }

  String _scaleLabel(double scale) => switch (scale) {
        0.85 => '小',
        1.0 => '標準',
        1.15 => '大',
        1.3 => '特大',
        _ => '標準',
      };

  String _themeModeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.system => '跟隨系統',
        ThemeMode.light => '淺色模式',
        ThemeMode.dark => '深色模式',
      };
}
