import 'package:flutter/material.dart';

class ExtractPage extends StatelessWidget {
  const ExtractPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('提取参数')),
      body: const Center(child: Text('EXIF 提取页')),
    );
  }
}
