import 'package:flutter/material.dart';

class RadioPlayerScreen extends StatelessWidget {
  const RadioPlayerScreen({
    super.key,
    required this.programId,
  });

  final int programId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('播放器')),
      body: Center(
        child: Text('節目 #$programId'),
      ),
    );
  }
}
