import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/more/providers/push_settings_provider.dart';
import 'package:hakka_news/features/more/providers/settings_provider.dart';

void main() {
  group('SettingsNotifier', () {
    late SettingsNotifier notifier;

    setUp(() {
      notifier = SettingsNotifier();
    });

    test('default textScale is 1.0', () {
      expect(notifier.state.textScale, 1.0);
    });

    test('setTextScale updates value', () {
      notifier.setTextScale(1.3);
      expect(notifier.state.textScale, 1.3);
    });

    test('default themeMode is system', () {
      expect(notifier.state.themeMode, ThemeMode.system);
    });

    test('setThemeMode updates value', () {
      notifier.setThemeMode(ThemeMode.dark);
      expect(notifier.state.themeMode, ThemeMode.dark);
    });
  });

  group('PushSettingsNotifier', () {
    late PushSettingsNotifier notifier;

    setUp(() {
      notifier = PushSettingsNotifier();
    });

    test('all toggles default to true', () {
      expect(notifier.state.breakingNews, true);
      expect(notifier.state.newPoll, true);
      expect(notifier.state.newProgram, true);
    });

    test('setBreakingNews toggles value', () {
      notifier.setBreakingNews(false);
      expect(notifier.state.breakingNews, false);
    });

    test('setNewPoll toggles value', () {
      notifier.setNewPoll(false);
      expect(notifier.state.newPoll, false);
    });

    test('setNewProgram toggles value', () {
      notifier.setNewProgram(false);
      expect(notifier.state.newProgram, false);
    });
  });
}
