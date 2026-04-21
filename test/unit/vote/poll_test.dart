import 'package:flutter_test/flutter_test.dart';
import 'package:hakka_news/features/vote/domain/poll.dart';

void main() {
  group('Poll.fromJson', () {
    test('parses complete poll with options', () {
      final json = {
        'id': 1,
        'title': '你覺得壯壯卡政策實用嗎？',
        'category': '生活議題',
        'description': '新竹市壯壯卡政策...',
        'options': [
          {'id': 1, 'text': '非常實用', 'votes': 1247, 'percentage': 49.3},
          {'id': 2, 'text': '還好', 'votes': 890, 'percentage': 35.2},
        ],
        'total_votes': 2137,
        'status': 'active',
        'expires_at': '2026-05-01T23:59:59+08:00',
        'created_at': '2026-04-15T10:00:00+08:00',
        'voted_by_user': null,
      };

      final poll = Poll.fromJson(json);

      expect(poll.id, 1);
      expect(poll.title, '你覺得壯壯卡政策實用嗎？');
      expect(poll.category, '生活議題');
      expect(poll.options.length, 2);
      expect(poll.totalVotes, 2137);
      expect(poll.isActive, true);
      expect(poll.hasVoted, false);
    });

    test('hasVoted is true when voted_by_user is set', () {
      final json = {
        'id': 1,
        'title': 'Test',
        'category': 'Test',
        'options': [],
        'total_votes': 100,
        'status': 'active',
        'expires_at': '2026-05-01T00:00:00',
        'created_at': '2026-04-01T00:00:00',
        'voted_by_user': 2,
      };

      final poll = Poll.fromJson(json);

      expect(poll.hasVoted, true);
      expect(poll.votedByUser, 2);
    });

    test('isActive is false for closed polls', () {
      final json = {
        'id': 1,
        'title': 'Test',
        'category': 'Test',
        'options': [],
        'total_votes': 50,
        'status': 'closed',
        'expires_at': '2026-04-01T00:00:00',
        'created_at': '2026-03-01T00:00:00',
        'voted_by_user': null,
      };

      final poll = Poll.fromJson(json);

      expect(poll.isActive, false);
    });
  });

  group('PollOption.fromJson', () {
    test('parses option with percentage', () {
      final json = {
        'id': 1,
        'text': '非常實用，建議孩子使用',
        'votes': 1247,
        'percentage': 49.3,
      };

      final option = PollOption.fromJson(json);

      expect(option.id, 1);
      expect(option.text, '非常實用，建議孩子使用');
      expect(option.votes, 1247);
      expect(option.percentage, 49.3);
    });
  });
}
