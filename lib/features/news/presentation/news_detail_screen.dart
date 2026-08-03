import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/more/providers/bookmark_provider.dart';
import '../../../widgets/category_tag.dart';
import '../../../widgets/error_state_widget.dart';
import '../../../widgets/hakka_network_image.dart';
import '../../../widgets/login_prompt_sheet.dart';
import '../providers/news_providers.dart';
import 'widgets/tts_fab.dart';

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
  @override
  void dispose() {
    // Stop TTS when leaving detail page (TTS doesn't support background)
    // We can't use ref in dispose, but the provider stays alive
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final articleAsync = ref.watch(newsDetailProvider(widget.newsId));
    final bookmarks = ref.watch(bookmarkListProvider);
    final isBookmarked = bookmarks.any((b) => b.postId == widget.newsId);
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: articleAsync.when(
        data: (article) => CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              actions: [
                // Bookmark button
                IconButton(
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: isBookmarked ? AppColors.primary : null,
                  ),
                  onPressed: () => _toggleBookmark(
                    article,
                    isBookmarked,
                    authState.canAccessProtected,
                  ),
                ),
                // Share button
                IconButton(
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () {
                    Share.share('${article.title}\n${article.webUrl}');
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
                      factoryBuilder: () => _HakkaWidgetFactory(),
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
        error: (_, _) => ErrorStateWidget(
          message: '文章載入失敗',
          onRetry: () => ref.invalidate(newsDetailProvider(widget.newsId)),
        ),
      ),
      floatingActionButton: articleAsync.whenOrNull(
        data: (article) => TtsFab(ttsUrl: article.ttsUrl),
      ),
    );
  }

  Future<void> _toggleBookmark(
    dynamic article,
    bool isCurrentlyBookmarked,
    bool isAuthenticated,
  ) async {
    if (!isAuthenticated) {
      final loggedIn = await LoginPromptSheet.show(
        context,
        ref,
        feature: '收藏文章',
      );
      if (!loggedIn) return;
    }

    final notifier = ref.read(bookmarkListProvider.notifier);

    if (isCurrentlyBookmarked) {
      notifier.removeByPostId(widget.newsId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已取消收藏'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } else {
      notifier.addBookmark(
        postId: article.id as int,
        postTitle: article.title as String,
        postExcerpt: article.excerpt as String,
        postThumbnail: article.thumbnailUrl as String?,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('已加入收藏'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    }
  }
}

/// 內文圖片同樣受圖床防盜鏈限制，需帶 Referer。
class _HakkaWidgetFactory extends WidgetFactory {
  @override
  ImageProvider? imageProviderFromNetwork(String url) =>
      url.isNotEmpty ? NetworkImage(url, headers: hakkaImageHeaders) : null;
}
