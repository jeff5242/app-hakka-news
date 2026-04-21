import 'package:flutter/material.dart';

class PushSettingsScreen extends StatelessWidget {
  const PushSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推播通知設定')),
      body: const Center(
        child: Text('推播設定'),
      ),
    );
  }
}
