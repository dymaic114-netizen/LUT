import 'dart:io';

import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/data/services/image_export_service.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/presentation/widgets/export_template.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

class ExportPage extends ConsumerStatefulWidget {
  const ExportPage({super.key, required this.uuid});

  final String uuid;

  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  ExportTemplate _selectedTemplate = ExportTemplate.pureWhite;
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(presetDetailProvider(widget.uuid));

    return Scaffold(
      appBar: AppBar(title: const Text('导出长图')),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text('加载失败', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(presetDetailProvider(widget.uuid)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
        data: (card) {
          if (card == null) {
            return Center(
              child: Text('预设不存在', style: Theme.of(context).textTheme.titleMedium),
            );
          }
          return _ExportContent(
            card: card,
            selectedTemplate: _selectedTemplate,
            isExporting: _isExporting,
            onTemplateSelected: (t) => setState(() => _selectedTemplate = t),
            onExport: () => _doExport(card),
          );
        },
      ),
    );
  }

  Future<void> _doExport(PresetCard card) async {
    setState(() => _isExporting = true);
    try {
      final service = ImageExportService();
      final file = await service.exportLongImage(
        card: card,
        template: _selectedTemplate,
      );

      if (!mounted) return;
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: '${card.name} - 参数长图',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导出失败: $e')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }
}

class _ExportContent extends StatelessWidget {
  const _ExportContent({
    required this.card,
    required this.selectedTemplate,
    required this.isExporting,
    required this.onTemplateSelected,
    required this.onExport,
  });

  final PresetCard card;
  final ExportTemplate selectedTemplate;
  final bool isExporting;
  final ValueChanged<ExportTemplate> onTemplateSelected;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text('选择模板风格', style: theme.textTheme.titleSmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: ExportTemplate.values.map((t) {
              final isSelected = t == selectedTemplate;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _TemplateCard(
                    template: t,
                    isSelected: isSelected,
                    onTap: () => onTemplateSelected(t),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _PreviewArea(card: card, template: selectedTemplate),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: isExporting ? null : onExport,
                icon: isExporting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.share_outlined),
                label: Text(isExporting ? '导出中...' : '导出并分享'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.isSelected,
    required this.onTap,
  });

  final ExportTemplate template;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final (bgColor, label) = switch (template) {
      ExportTemplate.pureWhite => (Colors.white, '纯白'),
      ExportTemplate.darkMode => (const Color(0xFF1A1A2E), '暗黑'),
      ExportTemplate.filmBorder => (const Color(0xFF0A0A0A), '胶片'),
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: isSelected ? 2.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              template.icon,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: template == ExportTemplate.pureWhite ? Colors.black87 : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewArea extends StatelessWidget {
  const _PreviewArea({required this.card, required this.template});

  final PresetCard card;
  final ExportTemplate template;

  @override
  Widget build(BuildContext context) {
    final (bg, text, sub) = switch (template) {
      ExportTemplate.pureWhite => (Colors.white, Colors.black87, Colors.grey),
      ExportTemplate.darkMode => (const Color(0xFF1A1A2E), const Color(0xFFE8E8E8), const Color(0xFF888899)),
      ExportTemplate.filmBorder => (const Color(0xFF0A0A0A), const Color(0xFFE8E0D0), const Color(0xFFAA9988)),
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (card.sampleImagePath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.file(
                  File(card.sampleImagePath!),
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => SizedBox(
                    height: 120,
                    child: Center(child: Icon(Icons.image_outlined, color: sub, size: 32)),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(card.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: text)),
            const SizedBox(height: 8),
            if (card.parameters != null) ...[
              _PreviewParams(card: card, textColor: text, subColor: sub),
              const SizedBox(height: 8),
            ],
            if (card.tags.isNotEmpty)
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: card.tags.map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: sub.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: Text('#$t', style: TextStyle(fontSize: 10, color: sub)),
                )).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _PreviewParams extends StatelessWidget {
  const _PreviewParams({required this.card, required this.textColor, required this.subColor});

  final PresetCard card;
  final Color textColor;
  final Color subColor;

  @override
  Widget build(BuildContext context) {
    final p = card.parameters;
    final sp = card.styleParams;

    final entries = <_KV>[
      if (p?.iso != null) _KV('ISO', '${p!.iso}'),
      if (p?.shutterSpeed != null) _KV('快门', p!.shutterSpeed!),
      if (p?.aperture != null) _KV('光圈', p!.aperture!),
      if (p?.focalLength != null) _KV('焦距', p!.focalLength!),
      if (p?.whiteBalance != null) _KV('白平衡', '${p!.whiteBalance}K'),
      if (p?.exposureComp != null) _KV('曝光补偿', p!.exposureComp!),
      if (p?.focusMode != null) _KV('对焦', p!.focusMode!),
      if (p?.deviceModel != null) _KV('设备', p!.deviceModel!),
      if (sp?.tone != null) _KV('色调', '${sp!.tone}'),
      if (sp?.colorTemp != null) _KV('色温偏移', '${sp!.colorTemp}'),
      if (sp?.colorTone != null) _KV('色调风格', '${sp!.colorTone}'),
      if (sp?.vibrance != null) _KV('自然饱和度', '${sp!.vibrance}'),
      if (sp?.texture != null) _KV('纹理', '${sp!.texture}'),
    ];

    if (entries.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: entries.map((e) => RichText(
        text: TextSpan(
          children: [
            TextSpan(text: '${e.label} ', style: TextStyle(fontSize: 10, color: subColor)),
            TextSpan(text: e.value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: textColor)),
          ],
        ),
      )).toList(),
    );
  }
}

class _KV {
  const _KV(this.label, this.value);
  final String label;
  final String value;
}
