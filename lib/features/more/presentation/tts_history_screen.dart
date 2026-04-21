import 'package:flutter/material.dart';

class TtsHistoryScreen extends StatelessWidget {
  const TtsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI 客語朗讀')),
      body: const Center(
        child: Text('朗讀紀錄'),
      ),
    );
  }
}
