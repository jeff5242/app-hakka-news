import '../../../core/network/app_api_client.dart';
import '../domain/poll.dart';

abstract class VoteRepository {
  Future<List<Poll>> getPolls({String status = 'active'});
  Future<Poll> getPollDetail(int pollId);
  Future<Poll> submitVote(int pollId, int optionId);
}

class ApiVoteRepository implements VoteRepository {
  ApiVoteRepository({required this.client});

  final AppApiClient client;

  @override
  Future<List<Poll>> getPolls({String status = 'active'}) async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '/api/polls',
      queryParameters: {'status': status},
    );
    final items = response.data!['items'] as List<dynamic>;
    return items
        .map((e) => Poll.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Poll> getPollDetail(int pollId) async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '/api/polls/$pollId',
    );
    return Poll.fromJson(response.data!);
  }

  @override
  Future<Poll> submitVote(int pollId, int optionId) async {
    final response = await client.dio.post<Map<String, dynamic>>(
      '/api/polls/$pollId/vote',
      data: {'option_id': optionId},
    );
    return Poll.fromJson(response.data!);
  }
}
