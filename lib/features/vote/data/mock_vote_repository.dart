import '../../../core/exceptions/app_exceptions.dart';
import '../domain/poll.dart';
import 'vote_repository.dart';

class MockVoteRepository implements VoteRepository {
  final _votedPolls = <int, int>{}; // pollId → optionId

  static List<Poll> _makePolls() => [
        Poll(
          id: 1,
          title: '你覺得「壯壯卡」政策實用嗎？',
          category: '生活議題',
          description: '新竹市壯壯卡政策上路，針對2至12歲孩童可免費領取鮮奶或豆漿。',
          options: const [
            PollOption(id: 1, text: '非常實用，建議孩子使用', votes: 1247, percentage: 49.3),
            PollOption(id: 2, text: '還好，要看後續配套', votes: 890, percentage: 35.2),
            PollOption(id: 3, text: '不太需要', votes: 234, percentage: 9.3),
            PollOption(id: 4, text: '沒有意見', votes: 156, percentage: 6.2),
          ],
          totalVotes: 2527,
          status: 'active',
          expiresAt: DateTime.now().add(const Duration(days: 10)),
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
        Poll(
          id: 2,
          title: '你認為AI客語教學對客語保存有幫助嗎？',
          category: '科技議題',
          options: const [
            PollOption(id: 5, text: '非常有幫助', votes: 890, percentage: 62.1),
            PollOption(id: 6, text: '有一些幫助', votes: 356, percentage: 24.8),
            PollOption(id: 7, text: '效果有限', votes: 120, percentage: 8.4),
            PollOption(id: 8, text: '不確定', votes: 68, percentage: 4.7),
          ],
          totalVotes: 1434,
          status: 'active',
          expiresAt: DateTime.now().add(const Duration(days: 7)),
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        Poll(
          id: 3,
          title: '你最想在客新聞App看到什麼功能？',
          category: '產品回饋',
          options: const [
            PollOption(id: 9, text: '客語學習專區', votes: 445, percentage: 38.2),
            PollOption(id: 10, text: '客庄旅遊地圖', votes: 312, percentage: 26.8),
            PollOption(id: 11, text: '社群討論區', votes: 234, percentage: 20.1),
            PollOption(id: 12, text: '直播互動', votes: 174, percentage: 14.9),
          ],
          totalVotes: 1165,
          status: 'active',
          expiresAt: DateTime.now().add(const Duration(days: 14)),
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Poll(
          id: 4,
          title: '你支持桐花祭列為國定假日嗎？',
          category: '文化議題',
          options: const [
            PollOption(id: 13, text: '非常支持', votes: 1200, percentage: 60.0),
            PollOption(id: 14, text: '支持但不需放假', votes: 500, percentage: 25.0),
            PollOption(id: 15, text: '不支持', votes: 300, percentage: 15.0),
          ],
          totalVotes: 2000,
          status: 'closed',
          expiresAt: DateTime.now().subtract(const Duration(days: 2)),
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
        ),
        Poll(
          id: 5,
          title: '你最常用哪種方式收聽客語廣播？',
          category: '媒體使用',
          options: const [
            PollOption(id: 16, text: '手機App', votes: 780, percentage: 52.0),
            PollOption(id: 17, text: '車上收音機', votes: 420, percentage: 28.0),
            PollOption(id: 18, text: '網路串流', votes: 210, percentage: 14.0),
            PollOption(id: 19, text: '傳統收音機', votes: 90, percentage: 6.0),
          ],
          totalVotes: 1500,
          status: 'closed',
          expiresAt: DateTime.now().subtract(const Duration(days: 5)),
          createdAt: DateTime.now().subtract(const Duration(days: 20)),
        ),
      ];

  @override
  Future<List<Poll>> getPolls({String status = 'active'}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _makePolls()
        .where((p) => p.status == status)
        .map((p) => _applyVotedStatus(p))
        .toList();
  }

  @override
  Future<Poll> getPollDetail(int pollId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final poll = _makePolls().firstWhere((p) => p.id == pollId);
    return _applyVotedStatus(poll);
  }

  @override
  Future<Poll> submitVote(int pollId, int optionId) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (_votedPolls.containsKey(pollId)) {
      throw const ConflictException(message: '您已經投過此議題');
    }

    _votedPolls[pollId] = optionId;

    final poll = _makePolls().firstWhere((p) => p.id == pollId);
    // Simulate vote increment
    final updatedOptions = poll.options.map((o) {
      if (o.id == optionId) {
        return PollOption(
          id: o.id,
          text: o.text,
          votes: o.votes + 1,
          percentage: o.percentage,
        );
      }
      return o;
    }).toList();

    return Poll(
      id: poll.id,
      title: poll.title,
      category: poll.category,
      description: poll.description,
      options: updatedOptions,
      totalVotes: poll.totalVotes + 1,
      status: poll.status,
      expiresAt: poll.expiresAt,
      createdAt: poll.createdAt,
      votedByUser: optionId,
    );
  }

  Poll _applyVotedStatus(Poll poll) {
    final votedOption = _votedPolls[poll.id];
    if (votedOption == null) return poll;
    return Poll(
      id: poll.id,
      title: poll.title,
      category: poll.category,
      description: poll.description,
      options: poll.options,
      totalVotes: poll.totalVotes,
      status: poll.status,
      expiresAt: poll.expiresAt,
      createdAt: poll.createdAt,
      votedByUser: votedOption,
    );
  }
}
