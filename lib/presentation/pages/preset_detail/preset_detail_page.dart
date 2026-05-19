import 'dart:io';

import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/application/providers/xiaomi_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/presentation/widgets/param_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PresetDetailPage extends ConsumerWidget {
  const PresetDetailPage({super.key, required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(presetDetailProvider(uuid));

    return Scaffold(
      appBar: AppBar(title: const Text('预设详情')),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text('加载失败', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(presetDetailProvider(uuid)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
        data: (card) {
          if (card == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text('预设不存在',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () => context.go('/'),
                    child: const Text('返回首页'),
                  ),
                ],
              ),
            );
          }

          return _DetailContent(card: card);
        },
      ),
      bottomNavigationBar: detailAsync.maybeWhen(
        data: (card) => card != null ? _BottomBar(card: card) : null,
        orElse: () => null,
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.card});

  final PresetCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (card.sampleImagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(card.sampleImagePath!),
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  card.name,
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              _TypeTag(type: card.type),
            ],
          ),
          const SizedBox(height: 16),
          ParamGrid(params: card.parameters),
          const SizedBox(height: 16),
          _NotesSection(notes: card.notes),
          if (card.tags.isNotEmpty) ...[
            const SizedBox(height: 16),
            _TagsSection(tags: card.tags, colorScheme: colorScheme),
          ],
        ],
      ),
    );
  }
}

class _TypeTag extends StatelessWidget {
  const _TypeTag({required this.type});

  final PresetType type;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, color) = switch (type) {
      PresetType.manual => ('Manual', colorScheme.tertiary),
      PresetType.style => ('Style', colorScheme.secondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _NotesSection extends StatelessWidget {
  const _NotesSection({required this.notes});

  final PresetNotes? notes;

  @override
  Widget build(BuildContext context) {
    if (notes == null) return const SizedBox.shrink();

    final entries = <_NoteEntry>[
      if (notes!.location != null)
        _NoteEntry(icon: Icons.location_on_outlined, text: notes!.location!),
      if (notes!.weather != null)
        _NoteEntry(icon: Icons.wb_sunny_outlined, text: notes!.weather!),
      if (notes!.lighting != null)
        _NoteEntry(icon: Icons.light_mode_outlined, text: notes!.lighting!),
      if (notes!.accessories != null)
        _NoteEntry(icon: Icons.camera_alt_outlined, text: notes!.accessories!),
      if (notes!.userNotes != null)
        _NoteEntry(icon: Icons.notes_outlined, text: notes!.userNotes!),
    ];

    if (entries.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('备注', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        ...entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(e.icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(e.text, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}

class _NoteEntry {
  const _NoteEntry({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

class _TagsSection extends StatelessWidget {
  const _TagsSection({required this.tags, required this.colorScheme});

  final List<String> tags;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('标签', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: tags.map((tag) {
            return Chip(
              label: Text(tag),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.card});

  final PresetCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exportState = ref.watch(xiaomiExportProvider);
    final isExporting = exportState.isLoading;

    return BottomAppBar(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            tooltip: '复制参数',
            onPressed: () => _copyParams(context),
          ),
          IconButton(
            icon: isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_outlined),
            tooltip: '小米分享',
            onPressed: isExporting ? null : () => _shareXiaomi(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: '编辑',
            onPressed: () => context.push('/preset/${card.uuid}/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: '删除',
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
    );
  }

  void _copyParams(BuildContext context) {
    final p = card.parameters;
    final n = card.notes;
    final lines = <String>[];

    lines.add('📷 ${card.name}');

    final paramParts = <String>[];
    if (p != null) {
      if (p.iso != null) paramParts.add('ISO: ${p.iso}');
      if (p.shutterSpeed != null) paramParts.add('快门: ${p.shutterSpeed}');
      if (p.aperture != null) paramParts.add('光圈: ${p.aperture}');
      if (p.focalLength != null) paramParts.add('焦距: ${p.focalLength}');
    }
    if (paramParts.isNotEmpty) lines.add(paramParts.join(' | '));

    final wbParts = <String>[];
    if (p != null) {
      if (p.whiteBalance != null) wbParts.add('白平衡: ${p.whiteBalance}K');
      if (p.exposureComp != null) wbParts.add('曝光补偿: ${p.exposureComp}');
    }
    if (wbParts.isNotEmpty) lines.add(wbParts.join(' | '));

    final noteParts = <String>[];
    if (n != null) {
      if (n.location != null) noteParts.add('📍 ${n.location}');
      if (n.weather != null) noteParts.add('🌤 ${n.weather}');
    }
    if (p?.deviceModel != null) noteParts.add('📱 ${p!.deviceModel}');
    if (noteParts.isNotEmpty) lines.add(noteParts.join(' | '));

    Clipboard.setData(ClipboardData(text: lines.join('\n')));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('参数已复制到剪贴板')),
    );
  }

  void _shareXiaomi(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导出小米预设包'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '将当前预设导出为小米相机预设包 ZIP 格式',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: '作者名',
                hintText: '输入你的名字',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final author = controller.text.trim().isEmpty
                  ? 'user'
                  : controller.text.trim();
              await ref
                  .read(xiaomiExportProvider.notifier)
                  .exportZip(card, author);
            },
            child: const Text('导出'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除预设'),
        content: Text('确定要删除"${card.name}"吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref
                  .read(presetDetailProvider(card.uuid).notifier)
                  .deleteCard();
              if (context.mounted) context.go('/');
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
