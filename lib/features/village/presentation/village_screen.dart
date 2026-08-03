import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/error_state_widget.dart';
import '../../news/providers/news_providers.dart';
import '../domain/village_category.dart';
import '../providers/village_providers.dart';
import 'widgets/village_card.dart';

class VillageScreen extends ConsumerStatefulWidget {
  const VillageScreen({super.key});

  @override
  ConsumerState<VillageScreen> createState() => _VillageScreenState();
}

class _VillageScreenState extends ConsumerState<VillageScreen> {
  int _selectedCategoryId = 1320;

  @override
  Widget build(BuildContext context) {
    final NewsListState state = ref.watch(villageListProvider(_selectedCategoryId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('客庄'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: villageCategories.map((category) {
                final isSelected = _selectedCategoryId == category.id;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCategoryId = category.id);
                      }
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    checkmarkColor: AppColors.primary,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await ref
              .read(villageListProvider(_selectedCategoryId).notifier)
              .refresh();
        },
        child: _buildBody(state),
      ),
    );
  }

  Widget _buildBody(NewsListState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (state.errorMessage != null) {
      return ErrorStateWidget(
        message: state.errorMessage!,
        onRetry: () => ref
            .read(villageListProvider(_selectedCategoryId).notifier)
            .loadInitial(),
      );
    } else if (state.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.landscape_outlined,
        message: '目前沒有客庄文章',
      );
    }

    return MasonryGridView.count(
      padding: const EdgeInsets.all(12),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      itemCount: state.articles.length + 1,
      itemBuilder: (context, index) {
        if (index == state.articles.length) {
          if (state.hasMore && !state.isLoadingMore) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref
                  .read(villageListProvider(_selectedCategoryId).notifier)
                  .loadMore();
            });
          }
          return state.isLoadingMore
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                )
              : const SizedBox.shrink();
        }

        final article = state.articles[index];
        return VillageCard(
          article: article,
          onTap: () => context.push('/news/${article.id}'),
        );
      },
    );
  }
}
