import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/error_state_widget.dart';
import '../../../widgets/shimmer_placeholder.dart';
import '../providers/video_providers.dart';
import 'widgets/reel_video_player.dart';

class VideoScreen extends ConsumerWidget {
  const VideoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoState = ref.watch(videoListProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('影音', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ref.read(videoListProvider.notifier).refresh(),
        child: _buildBody(context, ref, videoState),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    VideoListState state,
  ) {
    if (state.isLoading && state.articles.isEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: 4,
        itemBuilder: (_, _) => const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: ShimmerPlaceholder(height: 200),
        ),
      );
    }

    if (state.errorMessage != null && state.articles.isEmpty) {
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

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: state.articles.length + (state.hasMore ? 1 : 0),
      onPageChanged: (index) {
        if (index == state.articles.length - 1 && !state.isLoadingMore && state.hasMore) {
          ref.read(videoListProvider.notifier).loadMore();
        }
      },
      itemBuilder: (context, index) {
        if (index == state.articles.length) {
          // Load more trigger fallback if onPageChanged wasn't enough
          if (!state.isLoadingMore) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(videoListProvider.notifier).loadMore();
            });
          }
          return const Center(
            child: SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          );
        }

        final article = state.articles[index];
        return ReelVideoPlayer(
          article: article,
          onTapContent: () => context.push('/news/${article.id}'),
        );
      },
    );
  }
}
