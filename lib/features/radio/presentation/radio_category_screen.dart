import 'package:flutter/material.dart';

class RadioCategoryScreen extends StatelessWidget {
  const RadioCategoryScreen({
    super.key,
    required this.categoryId,
  });

  final int categoryId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('廣播分類')),
      body: Center(
        child: Text('分類 #$categoryId'),
      ),
    );
  }
}
