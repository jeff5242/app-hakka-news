import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/auth/data/auth_repository.dart';
import 'package:hakka_news/features/auth/providers/auth_provider.dart';
import 'package:hakka_news/widgets/login_prompt_sheet.dart';

void main() {
  group('LoginPromptSheet', () {
    testWidgets('shows feature-specific message and login buttons',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (_) => const ProviderScope(
                        child: LoginPromptSheet(feature: '收藏文章'),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      // Open the bottom sheet
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('登入後即可收藏文章'), findsOneWidget);
      expect(find.text('Line 帳號登入'), findsOneWidget);
      expect(find.text('Google 帳號登入'), findsOneWidget);
      expect(find.text('取消'), findsOneWidget);
    });

    testWidgets('cancel button closes the sheet', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(MockAuthRepository()),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      builder: (_) => const ProviderScope(
                        child: LoginPromptSheet(feature: '參與投票'),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();

      // Sheet should be dismissed
      expect(find.text('登入後即可參與投票'), findsNothing);
    });
  });
}
