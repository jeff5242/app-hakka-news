import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../widgets/category_tag.dart';
import '../../../widgets/error_state_widget.dart';
import '../providers/news_providers.dart';

class NewsDetailScreen extends ConsumerStatefulWidget {
  const NewsDetailScreen({
    super.key,
    required this.newsId,
  });

  final int newsId;

  @override
  ConsumerState<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends ConsumerState<NewsDetailScreen> {
  bool _isBookmarked = false;

  @override
  Widget build(BuildContext context) {
    final articleAsync = ref.watch(newsDetailProvider(widget.newsId));

    return Scaffold(
      body: articleAsync.when(
        data: (article) => CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              actions: [
                IconButton(
                  icon: Icon(
                    _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: _isBookmarked ? AppColors.primary : null,
                  ),
                  onPressed: () {
                    setState(() => _isBookmarked = !_isBookmarked);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          _isBookmarked ? '已加入收藏' : '已取消收藏',
                        ),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () {
                    Share.share(
                      '${article.title}\n${article.webUrl}',
                    );
                  },
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category tags
                    if (article.categoryNames.isNotEmpty)
                      Wrap(
                        spacing: AppSpacing.xs,
                        children: article.categoryNames
                            .map((name) => CategoryTag(name: name))
                            .toList(),
                      ),
                    const SizedBox(height: AppSpacing.sm),

                    // Title
                    Text(
                      article.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    // Author + date
                    Row(
                      children: [
                        if (article.authorName != null) ...[
                          Text(
                            article.authorName!,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            child: Text(
                              '·',
                              style: TextStyle(color: Colors.grey[400]),
                            ),
                          ),
                        ],
                        Text(
                          DateFormatter.fullDate(article.publishedAt),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),

                    // Article content (HTML)
                    HtmlWidget(
                      article.content,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        height: 1.8,
                      ),
                    ),

                    // Bottom padding for FAB
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => ErrorStateWidget(
          message: '文章載入失敗',
          onRetry: () => ref.invalidate(newsDetailProvider(widget.newsId)),
        ),
      ),
      // TTS FAB placeholder — will be implemented in Phase 6
      floatingActionButton: articleAsync.whenOrNull(
        data: (article) => article.ttsUrl != null
            ? FloatingActionButton(
                onPressed: () {
                  // TODO: Phase 6 — TTS playback
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('AI 語音播報 (Phase 6)')),
                  );
                },
                backgroundColor: AppColors.primary,
                child: const Icon(Icons.mic, color: Colors.white),
              )
            : null,
      ),
    );
  }
}
