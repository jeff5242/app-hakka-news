import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/exceptions/app_exceptions.dart';
import '../data/mock_vote_repository.dart';
import '../data/vote_repository.dart';
import '../domain/poll.dart';

final voteRepositoryProvider = Provider<VoteRepository>((ref) {
  return MockVoteRepository();
});

final activePollsProvider = FutureProvider<List<Poll>>((ref) {
  return ref.read(voteRepositoryProvider).getPolls(status: 'active');
});

final closedPollsProvider = FutureProvider<List<Poll>>((ref) {
  return ref.read(voteRepositoryProvider).getPolls(status: 'closed');
});

final pollDetailProvider =
    FutureProvider.family<Poll, int>((ref, pollId) {
  return ref.read(voteRepositoryProvider).getPollDetail(pollId);
});

// Vote submission state
class VoteSubmitState {
  const VoteSubmitState({
    this.selectedOptionId,
    this.isSubmitting = false,
    this.hasVoted = false,
    this.votedOptionId,
    this.updatedPoll,
    this.errorMessage,
  });

  final int? selectedOptionId;
  final bool isSubmitting;
  final bool hasVoted;
  final int? votedOptionId;
  final Poll? updatedPoll;
  final String? errorMessage;
}

class VoteSubmitNotifier extends StateNotifier<VoteSubmitState> {
  VoteSubmitNotifier({
    required this.repository,
    required this.pollId,
    int? initialVotedOption,
  }) : super(VoteSubmitState(
          hasVoted: initialVotedOption != null,
          votedOptionId: initialVotedOption,
        ));

  final VoteRepository repository;
  final int pollId;

  void selectOption(int optionId) {
    if (state.hasVoted || state.isSubmitting) return;
    state = VoteSubmitState(selectedOptionId: optionId);
  }

  Future<void> submit() async {
    final optionId = state.selectedOptionId;
    if (optionId == null || state.isSubmitting) return;

    state = VoteSubmitState(
      selectedOptionId: optionId,
      isSubmitting: true,
    );

    try {
      final updated = await repository.submitVote(pollId, optionId);
      state = VoteSubmitState(
        hasVoted: true,
        votedOptionId: optionId,
        updatedPoll: updated,
      );
    } on ConflictException {
      state = VoteSubmitState(
        hasVoted: true,
        votedOptionId: optionId,
        errorMessage: '您已經投過此議題',
      );
    } on AppException catch (e) {
      state = VoteSubmitState(
        selectedOptionId: optionId,
        errorMessage: e.message,
      );
    }
  }
}

final voteSubmitProvider = StateNotifierProvider.family<
    VoteSubmitNotifier, VoteSubmitState, int>(
  (ref, pollId) {
    final repo = ref.read(voteRepositoryProvider);
    return VoteSubmitNotifier(repository: repo, pollId: pollId);
  },
);
