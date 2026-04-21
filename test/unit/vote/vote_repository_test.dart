import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/core/exceptions/app_exceptions.dart';
import 'package:hakka_news/features/vote/data/mock_vote_repository.dart';

void main() {
  late MockVoteRepository repository;

  setUp(() {
    repository = MockVoteRepository();
  });

  group('MockVoteRepository.getPolls', () {
    test('returns active polls', () async {
      final polls = await repository.getPolls(status: 'active');

      expect(polls.length, 3);
      for (final poll in polls) {
        expect(poll.isActive, true);
      }
    });

    test('returns closed polls', () async {
      final polls = await repository.getPolls(status: 'closed');

      expect(polls.length, 2);
      for (final poll in polls) {
        expect(poll.isActive, false);
      }
    });
  });

  group('MockVoteRepository.submitVote', () {
    test('returns updated poll with votedByUser set', () async {
      final result = await repository.submitVote(1, 1);

      expect(result.votedByUser, 1);
      expect(result.totalVotes, 2528);
    });

    test('throws ConflictException on double vote', () async {
      await repository.submitVote(1, 1);

      expect(
        () => repository.submitVote(1, 2),
        throwsA(isA<ConflictException>()),
      );
    });

    test('different polls can be voted independently', () async {
      await repository.submitVote(1, 1);
      final result2 = await repository.submitVote(2, 5);

      expect(result2.votedByUser, 5);
    });
  });

  group('MockVoteRepository.getPollDetail', () {
    test('reflects voted status after voting', () async {
      await repository.submitVote(1, 2);

      final poll = await repository.getPollDetail(1);

      expect(poll.votedByUser, 2);
      expect(poll.hasVoted, true);
    });
  });
}
