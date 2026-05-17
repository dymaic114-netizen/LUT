import 'package:flutter/material.dart';

class PresetDetailPage extends StatelessWidget {
  const PresetDetailPage({super.key, required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('预设详情')),
      body: Center(child: Text('预设详情: $uuid')),
    );
  }
}
