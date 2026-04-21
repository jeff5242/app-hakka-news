import 'package:flutter/material.dart';

class NewsDetailScreen extends StatelessWidget {
  const NewsDetailScreen({
    super.key,
    required this.newsId,
  });

  final int newsId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('新聞詳情')),
      body: Center(
        child: Text('新聞 #$newsId'),
      ),
    );
  }
}
