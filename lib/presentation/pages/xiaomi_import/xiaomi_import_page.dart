import 'package:camera_param_carrier/application/providers/xiaomi_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class XiaomiImportPage extends ConsumerStatefulWidget {
  const XiaomiImportPage({super.key});

  @override
  ConsumerState<XiaomiImportPage> createState() => _XiaomiImportPageState();
}

class _XiaomiImportPageState extends ConsumerState<XiaomiImportPage> {
  final Set<String> _selectedUuids = {};

  @override
  Widget build(BuildContext context) {
    final importState = ref.watch(xiaomiImportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('小米预设导入')),
      body: importState.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('正在解析预设包...'),
            ],
          ),
        ),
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
              Text('解析失败', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () =>
                    ref.read(xiaomiImportProvider.notifier).pickAndParseZip(),
                child: const Text('重新选择'),
              ),
            ],
          ),
        ),
        data: (cards) => cards.isEmpty
            ? _EmptyState(onPick: _pickFiles)
            : _ParsedList(
                cards: cards,
                selectedUuids: _selectedUuids,
                onToggle: _toggleSelection,
                onSelectAll: () => _selectAll(cards),
                onImport: () => _importSelected(cards),
              ),
      ),
    );
  }

  Future<void> _pickFiles() async {
    _selectedUuids.clear();
    await ref.read(xiaomiImportProvider.notifier).pickAndParseZip();
  }

  void _toggleSelection(String uuid) {
    setState(() {
      if (_selectedUuids.contains(uuid)) {
        _selectedUuids.remove(uuid);
      } else {
        _selectedUuids.add(uuid);
      }
    });
  }

  void _selectAll(List<PresetCard> cards) {
    setState(() {
      if (_selectedUuids.length == cards.length) {
        _selectedUuids.clear();
      } else {
        _selectedUuids.clear();
        _selectedUuids.addAll(cards.map((c) => c.uuid));
      }
    });
  }

  Future<void> _importSelected(List<PresetCard> cards) async {
    final selected = cards.where((c) => _selectedUuids.contains(c.uuid)).toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择要导入的预设')),
      );
      return;
    }

    final confirmed = await _showImportSummary(context, selected);
    if (!confirmed || !mounted) return;

    final count = await ref
        .read(xiaomiImportProvider.notifier)
        .importSelected(selected);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('成功导入 $count 个预设')),
    );
    context.go('/');
  }

  Future<bool> _showImportSummary(BuildContext context, List<PresetCard> selected) async {
    final manualCount = selected.where((c) => c.type == PresetType.manual).length;
    final styleCount = selected.where((c) => c.type == PresetType.style).length;
    final warnings = _validateParams(selected);

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('确认导入'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('即将导入 ${selected.length} 个预设：'),
            const SizedBox(height: 8),
            if (manualCount > 0) Text('  Manual: $manualCount 个'),
            if (styleCount > 0) Text('  Style: $styleCount 个'),
            if (warnings.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber_outlined, size: 16,
                            color: Theme.of(ctx).colorScheme.error),
                        const SizedBox(width: 4),
                        Text('参数异常',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(ctx).colorScheme.onErrorContainer,
                            )),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...warnings.take(5).map((w) => Text(w,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(ctx).colorScheme.onErrorContainer,
                        ))),
                    if (warnings.length > 5)
                      Text('...还有 ${warnings.length - 5} 条提示',
                          style: TextStyle(fontSize: 12,
                              color: Theme.of(ctx).colorScheme.onErrorContainer)),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('确认导入'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  List<String> _validateParams(List<PresetCard> cards) {
    final warnings = <String>[];
    for (final card in cards) {
      final p = card.parameters;
      if (p == null) {
        warnings.add('${card.name}: 无参数信息');
        continue;
      }
      final iso = p.iso;
      if (iso != null && iso <= 0) {
        warnings.add('${card.name}: ISO 异常 ($iso)');
      }
      if (p.shutterSpeed != null && p.shutterSpeed == '0') {
        warnings.add('${card.name}: 快门速度为 0');
      }
      if (p.aperture == null && p.iso == null && p.shutterSpeed == null) {
        warnings.add('${card.name}: 缺少核心参数 (ISO/快门/光圈)');
      }
    }
    return warnings;
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.folder_zip_outlined,
              size: 64,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              '选择小米预设包 ZIP 文件',
              style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '支持 Style 和 Manual 两种预设类型',
              style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('选择文件'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParsedList extends StatelessWidget {
  const _ParsedList({
    required this.cards,
    required this.selectedUuids,
    required this.onToggle,
    required this.onSelectAll,
    required this.onImport,
  });

  final List<PresetCard> cards;
  final Set<String> selectedUuids;
  final ValueChanged<String> onToggle;
  final VoidCallback onSelectAll;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final allSelected = selectedUuids.length == cards.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Text(
                '解析到 ${cards.length} 个预设',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Spacer(),
              TextButton(
                onPressed: onSelectAll,
                child: Text(allSelected ? '取消全选' : '全选'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: cards.length,
            itemBuilder: (context, index) {
              final card = cards[index];
              final isSelected = selectedUuids.contains(card.uuid);
              return _PresetItem(
                card: card,
                isSelected: isSelected,
                onToggle: () => onToggle(card.uuid),
              );
            },
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: selectedUuids.isNotEmpty ? onImport : null,
                icon: const Icon(Icons.download_outlined),
                label: Text(
                  selectedUuids.isNotEmpty
                      ? '导入 ${selectedUuids.length} 个预设'
                      : '请选择预设',
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PresetItem extends StatelessWidget {
  const _PresetItem({
    required this.card,
    required this.isSelected,
    required this.onToggle,
  });

  final PresetCard card;
  final bool isSelected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final params = card.parameters;

    final paramParts = <String>[];
    if (params != null) {
      if (params.iso != null) paramParts.add('ISO ${params.iso}');
      if (params.shutterSpeed != null) paramParts.add(params.shutterSpeed!);
      if (params.aperture != null) paramParts.add(params.aperture!);
      if (params.focalLength != null) paramParts.add(params.focalLength!);
      if (params.whiteBalance != null) paramParts.add('${params.whiteBalance}K');
    }
    if (card.styleParams != null) {
      final sp = card.styleParams!;
      if (sp.tone != null) paramParts.add('色调${sp.tone}');
      if (sp.colorTemp != null) paramParts.add('色温${sp.colorTemp}');
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (_) => onToggle(),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            card.name,
                            style: theme.textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _TypeBadge(type: card.type),
                      ],
                    ),
                    if (paramParts.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        paramParts.join('  ·  '),
                        style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final PresetType type;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, color) = switch (type) {
      PresetType.manual => ('Manual', colorScheme.tertiary),
      PresetType.style => ('Style', colorScheme.secondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
