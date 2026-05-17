import 'package:camera_param_carrier/presentation/widgets/preset_form.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ExtractPage extends StatelessWidget {
  const ExtractPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('提取参数')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: PresetForm(
          onSave: (card) => context.pop(),
        ),
      ),
    );
  }
}
