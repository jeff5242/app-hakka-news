import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../widgets/empty_state_widget.dart';
import '../../../widgets/error_state_widget.dart';
import '../providers/vote_providers.dart';
import 'widgets/vote_card.dart';

class VoteListScreen extends ConsumerWidget {
  const VoteListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeAsync = ref.watch(activePollsProvider);
    final closedAsync = ref.watch(closedPollsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('議題投票')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(activePollsProvider);
          ref.invalidate(closedPollsProvider);
        },
        child: ListView(
          children: [
            // Active polls
            activeAsync.when(
              data: (polls) {
                if (polls.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.how_to_vote_outlined,
                    message: '目前沒有進行中的投票',
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        '進行中',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    ...polls.map((poll) => VoteCard(
                          poll: poll,
                          onTap: () => context.push('/vote/${poll.id}'),
                        )),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
              error: (_, _) => ErrorStateWidget(
                message: '投票載入失敗',
                onRetry: () => ref.invalidate(activePollsProvider),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Closed polls
            closedAsync.when(
              data: (polls) {
                if (polls.isEmpty) return const SizedBox.shrink();
                return ExpansionTile(
                  title: Text(
                    '已結束 (${polls.length})',
                    style: const TextStyle(fontSize: 14),
                  ),
                  children: polls
                      .map((poll) => Opacity(
                            opacity: 0.6,
                            child: VoteCard(
                              poll: poll,
                              onTap: () => context.push('/vote/${poll.id}'),
                            ),
                          ))
                      .toList(),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
