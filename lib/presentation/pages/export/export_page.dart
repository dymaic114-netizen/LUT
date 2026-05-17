import 'package:flutter/material.dart';

class ExportPage extends StatelessWidget {
  const ExportPage({super.key, required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('导出')),
      body: Center(child: Text('导出预设: $uuid')),
    );
  }
}
