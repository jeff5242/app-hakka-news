import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../widgets/error_state_widget.dart';
import '../../../widgets/login_prompt_sheet.dart';
import '../providers/vote_providers.dart';
import 'widgets/result_chart.dart';

class VoteDetailScreen extends ConsumerWidget {
  const VoteDetailScreen({
    super.key,
    required this.voteId,
  });

  final int voteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pollAsync = ref.watch(pollDetailProvider(voteId));
    final voteState = ref.watch(voteSubmitProvider(voteId));
    final authState = ref.watch(authProvider);

    // Use updated poll from submission if available
    final showResult = voteState.hasVoted;

    return Scaffold(
      appBar: AppBar(title: const Text('議題投票')),
      body: pollAsync.when(
        data: (poll) {
          final displayPoll = voteState.updatedPoll ?? poll;
          final shouldShowResult = showResult || !displayPoll.isActive;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  displayPoll.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (displayPoll.description != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    displayPoll.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),

                if (shouldShowResult)
                  // Show results
                  ResultChart(
                    options: displayPoll.options,
                    totalVotes: displayPoll.totalVotes,
                    votedOptionId: voteState.votedOptionId,
                  )
                else ...[
                  // Show options for voting
                  // ignore: deprecated_member_use — RadioGroup not available in this Flutter version
                  ...displayPoll.options.map((option) => RadioListTile<int>(
                        value: option.id,
                        // ignore: deprecated_member_use
                        groupValue: voteState.selectedOptionId,
                        // ignore: deprecated_member_use
                        onChanged: voteState.isSubmitting
                            ? null
                            : (id) => ref
                                .read(voteSubmitProvider(voteId).notifier)
                                .selectOption(id!),
                        title: Text(option.text),
                        activeColor: AppColors.primary,
                      )),
                  const SizedBox(height: AppSpacing.lg),

                  // Submit button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: voteState.selectedOptionId != null &&
                              !voteState.isSubmitting
                          ? () => _handleSubmit(context, ref, authState.canAccessProtected)
                          : null,
                      child: voteState.isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('投下我的一票'),
                    ),
                  ),
                ],

                // Error message
                if (voteState.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(
                      voteState.errorMessage!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
              ],
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (_, _) => ErrorStateWidget(
          message: '投票載入失敗',
          onRetry: () => ref.invalidate(pollDetailProvider(voteId)),
        ),
      ),
    );
  }

  Future<void> _handleSubmit(
    BuildContext context,
    WidgetRef ref,
    bool isAuthenticated,
  ) async {
    if (!isAuthenticated) {
      final loggedIn = await LoginPromptSheet.show(
        context,
        ref,
        feature: '參與投票',
      );
      if (!loggedIn) return;
    }

    if (!context.mounted) return;

    // Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('確認投票'),
        content: const Text('投票後無法更改，確定要投票嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('確定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(voteSubmitProvider(voteId).notifier).submit();
    }
  }
}
