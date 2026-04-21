import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/error_state_widget.dart';
import '../../../widgets/shimmer_placeholder.dart';
import '../domain/news_article.dart';
import '../providers/video_providers.dart';

class VideoScreen extends ConsumerWidget {
  const VideoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoState = ref.watch(videoListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('影音')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () =>
            ref.read(videoListProvider.notifier).refresh(),
        child: _buildBody(context, ref, videoState),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    VideoListState state,
  ) {
    if (state.isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 4,
        itemBuilder: (_, _) => const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: ShimmerPlaceholder(height: 200),
        ),
      );
    }

    if (state.errorMessage != null) {
      return ErrorStateWidget(
        message: '影音載入失敗',
        onRetry: () => ref.read(videoListProvider.notifier).loadInitial(),
      );
    }

    if (state.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.videocam_off_outlined,
        message: '目前沒有影音內容',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: state.articles.length + (state.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.articles.length) {
          // Load more trigger
          if (!state.isLoadingMore) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(videoListProvider.notifier).loadMore();
            });
          }
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          );
        }

        final article = state.articles[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _VideoCard(
            article: article,
            onTap: () => context.push('/news/${article.id}'),
          ),
        );
      },
    );
  }
}

class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.article,
    this.onTap,
  });

  final NewsArticle article;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video thumbnail with play overlay
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (article.thumbnailUrl != null)
                    CachedNetworkImage(
                      imageUrl: article.thumbnailUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          Container(color: Colors.grey[300]),
                      errorWidget: (_, _, _) =>
                          Container(color: Colors.grey[300]),
                    )
                  else
                    Container(color: Colors.grey[300]),
                  // Play button overlay
                  Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                  // Category tag
                  if (article.categoryNames.isNotEmpty)
                    Positioned(
                      top: AppSpacing.sm,
                      left: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          article.categoryNames.first,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          // Title
          Text(
            article.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          // Meta info
          Row(
            children: [
              if (article.authorName != null) ...[
                Text(
                  article.authorName!,
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('·',
                      style: TextStyle(color: Colors.grey[400])),
                ),
              ],
              Text(
                DateFormatter.relativeTime(article.publishedAt),
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
