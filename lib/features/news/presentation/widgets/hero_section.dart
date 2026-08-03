import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../widgets/category_tag.dart';
import '../../../../widgets/hakka_network_image.dart';
import '../../domain/news_article.dart';

/// Bento Grid hero section showing up to 3 sticky posts.
class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.articles,
    this.onTap,
  });

  final List<NewsArticle> articles;
  final void Function(NewsArticle)? onTap;

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: articles.length >= 3
          ? _buildBentoGrid(context)
          : _buildSingleHero(context, articles.first),
    );
  }

  Widget _buildBentoGrid(BuildContext context) {
    return Column(
      children: [
        // Large hero card
        _HeroCard(
          article: articles[0],
          height: 200,
          onTap: () => onTap?.call(articles[0]),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Two small cards side by side
        Row(
          children: [
            Expanded(
              child: _HeroCard(
                article: articles[1],
                height: 120,
                compact: true,
                onTap: () => onTap?.call(articles[1]),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _HeroCard(
                article: articles[2],
                height: 120,
                compact: true,
                onTap: () => onTap?.call(articles[2]),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSingleHero(BuildContext context, NewsArticle article) {
    return _HeroCard(
      article: article,
      height: 200,
      onTap: () => onTap?.call(article),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.article,
    required this.height,
    this.compact = false,
    this.onTap,
  });

  final NewsArticle article;
  final double height;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background image
              if (article.thumbnailUrl != null)
                CachedNetworkImage(
                  imageUrl: article.thumbnailUrl!,
                  httpHeaders: hakkaImageHeaders,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(color: Colors.grey[300]),
                  errorWidget: (_, _, _) =>
                      Container(color: Colors.grey[300]),
                )
              else
                Container(color: AppColors.primary.withValues(alpha: 0.3)),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              // Content
              Positioned(
                left: AppSpacing.sm + 4,
                right: AppSpacing.sm + 4,
                bottom: AppSpacing.sm + 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (article.categoryNames.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: CategoryTag(
                          name: article.categoryNames.first,
                          inverted: true,
                        ),
                      ),
                    Text(
                      article.title,
                      maxLines: compact ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 13 : 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                    if (!compact) ...[
                      const SizedBox(height: 4),
                      Text(
                        DateFormatter.relativeTime(article.publishedAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
