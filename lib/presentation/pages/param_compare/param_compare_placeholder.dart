import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/presentation/pages/param_compare/param_compare_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ParamComparePlaceholder extends ConsumerWidget {
  const ParamComparePlaceholder({super.key, required this.uuids});

  final List<String> uuids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = <PresetCard>[];
    for (final uuid in uuids) {
      final asyncPreset = ref.watch(presetDetailProvider(uuid));
      asyncPreset.whenData((p) {
        if (p != null) presets.add(p);
      });
    }

    if (presets.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('参数对比')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return ParamComparePage(presets: presets);
  }
}
