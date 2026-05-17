import 'package:flutter/material.dart';

class PresetEditPage extends StatelessWidget {
  const PresetEditPage({super.key, required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('编辑预设')),
      body: Center(child: Text('编辑预设: $uuid')),
    );
  }
}
