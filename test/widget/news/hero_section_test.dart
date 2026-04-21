import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/news/domain/news_article.dart';
import 'package:hakka_news/features/news/presentation/widgets/hero_section.dart';

void main() {
  NewsArticle makeArticle(int id, {String title = 'Article'}) {
    return NewsArticle(
      id: id,
      title: '$title $id',
      content: '',
      excerpt: '',
      publishedAt: DateTime.now(),
      modifiedAt: DateTime.now(),
      authorId: 1,
      thumbnailUrl: null,
      categoryIds: const [1],
      categoryNames: const ['客庄'],
      tagIds: const [],
      webUrl: '',
    );
  }

  group('HeroSection', () {
    testWidgets('renders nothing when articles is empty', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: HeroSection(articles: [])),
        ),
      );

      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('renders single hero when less than 3 articles',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HeroSection(articles: [makeArticle(1)]),
          ),
        ),
      );

      expect(find.text('Article 1'), findsOneWidget);
    });

    testWidgets('renders bento grid with 3 articles', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HeroSection(
                articles: [
                  makeArticle(1),
                  makeArticle(2),
                  makeArticle(3),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Article 1'), findsOneWidget);
      expect(find.text('Article 2'), findsOneWidget);
      expect(find.text('Article 3'), findsOneWidget);
    });

    testWidgets('calls onTap with correct article', (tester) async {
      NewsArticle? tappedArticle;
      final articles = [makeArticle(1), makeArticle(2), makeArticle(3)];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HeroSection(
                articles: articles,
                onTap: (a) => tappedArticle = a,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Article 1'));
      expect(tappedArticle?.id, 1);
    });
  });
}
