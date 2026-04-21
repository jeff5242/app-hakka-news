import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/vote/data/mock_vote_repository.dart';
import 'package:hakka_news/features/vote/providers/vote_providers.dart';

void main() {
  late VoteSubmitNotifier notifier;
  late MockVoteRepository repository;

  setUp(() {
    repository = MockVoteRepository();
    notifier = VoteSubmitNotifier(repository: repository, pollId: 1);
  });

  group('VoteSubmitNotifier', () {
    test('initial state has no selection and not voted', () {
      expect(notifier.state.selectedOptionId, isNull);
      expect(notifier.state.hasVoted, false);
      expect(notifier.state.isSubmitting, false);
    });

    test('selectOption updates selectedOptionId', () {
      notifier.selectOption(2);

      expect(notifier.state.selectedOptionId, 2);
    });

    test('submit succeeds and sets hasVoted', () async {
      notifier.selectOption(1);
      await notifier.submit();

      expect(notifier.state.hasVoted, true);
      expect(notifier.state.votedOptionId, 1);
      expect(notifier.state.updatedPoll, isNotNull);
      expect(notifier.state.isSubmitting, false);
    });

    test('submit without selection does nothing', () async {
      await notifier.submit();

      expect(notifier.state.hasVoted, false);
    });

    test('selectOption does nothing after voting', () async {
      notifier.selectOption(1);
      await notifier.submit();

      notifier.selectOption(2);

      expect(notifier.state.votedOptionId, 1); // Not changed
    });

    test('double submit shows conflict error', () async {
      notifier.selectOption(1);
      await notifier.submit();

      // Create new notifier for same poll (already voted in repo)
      final notifier2 = VoteSubmitNotifier(repository: repository, pollId: 1);
      notifier2.selectOption(2);
      await notifier2.submit();

      expect(notifier2.state.hasVoted, true);
      expect(notifier2.state.errorMessage, '您已經投過此議題');
    });
  });
}
