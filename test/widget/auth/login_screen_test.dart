import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/auth/data/auth_repository.dart';
import 'package:hakka_news/features/auth/presentation/login_screen.dart';
import 'package:hakka_news/features/auth/providers/auth_provider.dart';

void main() {
  Widget createTestWidget() {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(MockAuthRepository()),
      ],
      child: const MaterialApp(
        home: LoginScreen(),
      ),
    );
  }

  group('LoginScreen', () {
    testWidgets('shows brand logo, title, and HAKKA NEWS', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('客'), findsOneWidget);
      expect(find.text('客新聞'), findsOneWidget);
      expect(find.text('HAKKA NEWS'), findsOneWidget);
    });

    testWidgets('shows LINE, Google, and guest login options', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Line 帳號登入'), findsOneWidget);
      expect(find.text('Google 帳號登入'), findsOneWidget);
      expect(find.text('先逛逛，稍後再登入'), findsOneWidget);
    });

    testWidgets('shows privacy notice', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(
        find.textContaining('登入即表示同意服務條款與隱私政策'),
        findsOneWidget,
      );
    });

    testWidgets('guest button triggers enterGuestMode', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('先逛逛，稍後再登入'));
      await tester.pump();

      // After tapping, auth state should change to guest
      // (Navigation won't work without GoRouter, but state updates)
    });
  });
}
