import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/domain/news_category.dart';
import 'package:hakka_news/features/news/presentation/widgets/category_tab_bar.dart';

void main() {
  const categories = [
    NewsCategory(id: 0, name: '最新', slug: 'latest'),
    NewsCategory(id: 1, name: '客庄', slug: 'hakka'),
    NewsCategory(id: 2, name: '政治', slug: 'politics'),
  ];

  group('CategoryTabBar', () {
    testWidgets('renders all category labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryTabBar(
              categories: categories,
              selectedId: null,
              onSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('最新'), findsOneWidget);
      expect(find.text('客庄'), findsOneWidget);
      expect(find.text('政治'), findsOneWidget);
    });

    testWidgets('calls onSelected with correct id when tapped',
        (tester) async {
      int? selectedId = -1;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryTabBar(
              categories: categories,
              selectedId: null,
              onSelected: (id) => selectedId = id,
            ),
          ),
        ),
      );

      await tester.tap(find.text('客庄'));
      expect(selectedId, 1);
    });

    testWidgets('calls onSelected with null for 最新 tab', (tester) async {
      int? selectedId = 99;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryTabBar(
              categories: categories,
              selectedId: 1,
              onSelected: (id) => selectedId = id,
            ),
          ),
        ),
      );

      await tester.tap(find.text('最新'));
      expect(selectedId, isNull);
    });
  });
}
