import 'package:flutter/material.dart';

class VoteDetailScreen extends StatelessWidget {
  const VoteDetailScreen({
    super.key,
    required this.voteId,
  });

  final int voteId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('議題投票')),
      body: Center(
        child: Text('投票 #$voteId'),
      ),
    );
  }
}
