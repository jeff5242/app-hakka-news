import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../widgets/empty_state_widget.dart';
import '../providers/news_providers.dart';
import 'widgets/news_card.dart';

class NewsSearchScreen extends ConsumerStatefulWidget {
  const NewsSearchScreen({super.key});

  @override
  ConsumerState<NewsSearchScreen> createState() => _NewsSearchScreenState();
}

class _NewsSearchScreenState extends ConsumerState<NewsSearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(newsSearchQueryProvider.notifier).state = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchResults = ref.watch(newsSearchResultProvider);
    final query = ref.watch(newsSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '搜尋新聞...',
            border: InputBorder.none,
          ),
          onChanged: _onSearchChanged,
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                ref.read(newsSearchQueryProvider.notifier).state = '';
              },
            ),
        ],
      ),
      body: query.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.search,
              message: '輸入關鍵字搜尋新聞',
            )
          : searchResults.when(
              data: (result) {
                if (result.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.search_off,
                    message: '找不到相關新聞',
                    subMessage: '試試其他關鍵字',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  itemCount: result.items.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                  ),
                  itemBuilder: (context, index) {
                    final article = result.items[index];
                    return NewsCard(
                      article: article,
                      onTap: () => context.push('/news/${article.id}'),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (_, _) => const EmptyStateWidget(
                icon: Icons.error_outline,
                message: '搜尋失敗，請稍後再試',
              ),
            ),
    );
  }
}
