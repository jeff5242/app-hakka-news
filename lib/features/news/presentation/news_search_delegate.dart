import 'package:flutter/material.dart';

class NewsSearchScreen extends StatelessWidget {
  const NewsSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('搜尋新聞')),
      body: const Center(
        child: Text('搜尋'),
      ),
    );
  }
}
