import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/error_state_widget.dart';
import '../../../widgets/shimmer_placeholder.dart';
import '../providers/news_providers.dart';
import 'widgets/category_tab_bar.dart';
import 'widgets/hero_section.dart';
import 'widgets/news_card.dart';
import 'widgets/quick_access_bar.dart';

class NewsListScreen extends ConsumerStatefulWidget {
  const NewsListScreen({super.key});

  @override
  ConsumerState<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends ConsumerState<NewsListScreen> {
  int? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final newsState = ref.watch(newsListProvider(_selectedCategoryId));
    final categoriesAsync = ref.watch(categoriesProvider);
    final stickyAsync = ref.watch(stickyPostsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  '客',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'HAKKA NEWS',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/news/search'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              // TODO: notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(stickyPostsProvider);
          await ref
              .read(newsListProvider(_selectedCategoryId).notifier)
              .refresh();
        },
        child: CustomScrollView(
          slivers: [
            // Hero section
            SliverToBoxAdapter(
              child: stickyAsync.when(
                data: (articles) => HeroSection(
                  articles: articles,
                  onTap: (article) => context.push('/news/${article.id}'),
                ),
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: ShimmerPlaceholder(height: 200),
                ),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            
            SliverToBoxAdapter(
              child: QuickAccessBar(
                onLearnHakkaTap: () {
                  setState(() => _selectedCategoryId = 1782);
                },
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // Category tab bar
            SliverToBoxAdapter(
              child: categoriesAsync.when(
                data: (categories) => CategoryTabBar(
                  categories: categories,
                  selectedId: _selectedCategoryId,
                  onSelected: (id) {
                    setState(() => _selectedCategoryId = id);
                  },
                ),
                loading: () => const SizedBox(height: 40),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            // News list
            if (newsState.isLoading)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, _) => const NewsCardSkeleton(),
                  childCount: 5,
                ),
              )
            else if (newsState.errorMessage != null)
              SliverFillRemaining(
                child: ErrorStateWidget(
                  message: newsState.errorMessage!,
                  onRetry: () => ref
                      .read(newsListProvider(_selectedCategoryId).notifier)
                      .loadInitial(),
                ),
              )
            else if (newsState.isEmpty)
              const SliverFillRemaining(
                child: EmptyStateWidget(
                  icon: Icons.article_outlined,
                  message: '目前沒有新聞',
                ),
              )
            else ...[
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == newsState.articles.length) {
                      // Trigger load more
                      if (newsState.hasMore && !newsState.isLoadingMore) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          ref
                              .read(newsListProvider(_selectedCategoryId)
                                  .notifier)
                              .loadMore();
                        });
                      }
                      return newsState.isLoadingMore
                          ? const Padding(
                              padding: EdgeInsets.all(16),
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
                            )
                          : const SizedBox(height: 16);
                    }

                    final article = newsState.articles[index];
                    return Column(
                      children: [
                        NewsCard(
                          article: article,
                          onTap: () => context.push('/news/${article.id}'),
                        ),
                        const Divider(height: 1, indent: 16, endIndent: 16),
                      ],
                    );
                  },
                  childCount: newsState.articles.length + 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
