import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/domain/news_article.dart';
import 'package:hakka_news/features/news/presentation/widgets/news_card.dart';

void main() {
  final article = NewsArticle(
    id: 1,
    title: '測試新聞標題',
    content: '<p>Content</p>',
    excerpt: 'Excerpt',
    publishedAt: DateTime.now().subtract(const Duration(hours: 3)),
    modifiedAt: DateTime.now(),
    authorId: 1,
    authorName: '記者',
    thumbnailUrl: null,
    categoryIds: const [1],
    categoryNames: const ['客庄'],
    tagIds: const [],
    webUrl: 'https://example.com',
  );

  Widget createWidget({NewsArticle? articleOverride, VoidCallback? onTap}) {
    return MaterialApp(
      home: Scaffold(
        body: NewsCard(
          article: articleOverride ?? article,
          onTap: onTap,
        ),
      ),
    );
  }

  group('NewsCard', () {
    testWidgets('displays title', (tester) async {
      await tester.pumpWidget(createWidget());
      expect(find.text('測試新聞標題'), findsOneWidget);
    });

    testWidgets('displays category tag', (tester) async {
      await tester.pumpWidget(createWidget());
      expect(find.text('客庄'), findsOneWidget);
    });

    testWidgets('displays relative time', (tester) async {
      await tester.pumpWidget(createWidget());
      expect(find.text('3小時前'), findsOneWidget);
    });

    testWidgets('handles null thumbnail gracefully', (tester) async {
      await tester.pumpWidget(createWidget());
      // Should render without CachedNetworkImage
      expect(find.byType(NewsCard), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(createWidget(onTap: () => tapped = true));

      await tester.tap(find.byType(NewsCard));

      expect(tapped, true);
    });

    testWidgets('title truncates with ellipsis when too long', (tester) async {
      final longArticle = NewsArticle(
        id: 1,
        title: '這是一個非常長的標題' * 10,
        content: '',
        excerpt: '',
        publishedAt: DateTime.now(),
        modifiedAt: DateTime.now(),
        authorId: 1,
        categoryIds: const [],
        categoryNames: const [],
        tagIds: const [],
        webUrl: '',
      );
      await tester.pumpWidget(createWidget(articleOverride: longArticle));

      final textWidget = tester.widget<Text>(find.byType(Text).first);
      expect(textWidget.maxLines, 2);
      expect(textWidget.overflow, TextOverflow.ellipsis);
    });
  });
}
