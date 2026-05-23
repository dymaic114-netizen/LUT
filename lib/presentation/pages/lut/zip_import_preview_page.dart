import 'package:camera_param_carrier/application/providers/lut_provider.dart';
import 'package:camera_param_carrier/domain/models/zip_preview_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ZipImportPreviewPage extends ConsumerStatefulWidget {
  const ZipImportPreviewPage({
    super.key,
    required this.zipPath,
  });

  final String zipPath;

  @override
  ConsumerState<ZipImportPreviewPage> createState() =>
      _ZipImportPreviewPageState();
}

class _ZipImportPreviewPageState extends ConsumerState<ZipImportPreviewPage> {
  List<ZipPreviewEntry>? _entries;
  bool _loading = true;
  bool _importing = false;

  @override
  void initState() {
    super.initState();
    _scanZip();
  }

  Future<void> _scanZip() async {
    final entries =
        await ref.read(lutImportProvider.notifier).scanZip(widget.zipPath);
    if (mounted) {
      setState(() {
        _entries = entries;
        _loading = false;
      });
    }
  }

  Future<void> _doImport() async {
    if (_entries == null || _entries!.isEmpty) return;
    final selected = _entries!.where((e) => e.selected).toList();
    if (selected.isEmpty) return;

    setState(() => _importing = true);

    final items = await ref
        .read(lutImportProvider.notifier)
        .importFromZipPreview(widget.zipPath, _entries!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('成功导入 ${items.length} 个 LUT')),
    );
    context.go('/');
  }

  void _toggleEntry(int index) {
    setState(() {
      _entries![index].selected = !_entries![index].selected;
    });
  }

  void _toggleGroup(String category) {
    final groupEntries =
        _entries!.where((e) => e.userCategory == category).toList();
    final allSelected = groupEntries.every((e) => e.selected);
    setState(() {
      for (final e in groupEntries) {
        e.selected = !allSelected;
      }
    });
  }

  Future<void> _editCategory(String oldCategory) async {
    final controller = TextEditingController(text: oldCategory);
    final newCategory = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改分类'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '分类名称'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (newCategory != null && newCategory.isNotEmpty && mounted) {
      setState(() {
        for (final e in _entries!) {
          if (e.userCategory == oldCategory) {
            e.userCategory = newCategory;
          }
        }
      });
    }
  }

  Future<void> _editEntryCategory(ZipPreviewEntry entry) async {
    final controller = TextEditingController(text: entry.userCategory);
    final newCategory = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('修改 "${entry.fileName}" 的分类'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: '分类名称'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (newCategory != null && newCategory.isNotEmpty && mounted) {
      setState(() {
        entry.userCategory = newCategory;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final zipName =
        widget.zipPath.split('/').last.replaceAll(RegExp(r'\.zip$'), '');

    return PopScope(
      canPop: !_importing,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ZIP 导入预览'),
          actions: [
            if (_entries != null && !_importing)
              FilledButton(
                onPressed: _entries!.any((e) => e.selected) ? _doImport : null,
                child: Text(
                    '导入 (${_entries!.where((e) => e.selected).length})'),
              ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _entries == null || _entries!.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_outlined, size: 48,
                            color: colorScheme.onSurfaceVariant
                                .withValues(alpha: 0.5)),
                        const SizedBox(height: 12),
                        Text('ZIP 中未找到 .cube 文件',
                            style: theme.textTheme.titleMedium),
                      ],
                    ),
                  )
                : _importing
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('正在导入...'),
                          ],
                        ),
                      )
                    : _buildList(context, zipName),
      ),
    );
  }

  Widget _buildList(BuildContext context, String zipName) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // 按分类分组
    final grouped = <String, List<ZipPreviewEntry>>{};
    for (final entry in _entries!) {
      grouped.putIfAbsent(entry.userCategory, () => []).add(entry);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        // ZIP 信息
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Row(
            children: [
              Icon(Icons.archive_outlined,
                  size: 20, color: colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(zipName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    )),
              ),
              Text('${_entries!.length} 个 .cube 文件',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  )),
            ],
          ),
        ),
        const Divider(indent: 16, endIndent: 16),

        // 分类分组
        for (final category in grouped.keys) ...[
          // 分组标题
          InkWell(
            onTap: () => _editCategory(category),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleGroup(category),
                    child: Icon(
                      grouped[category]!.every((e) => e.selected)
                          ? Icons.check_box
                          : Icons.indeterminate_check_box_outlined,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(category,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        )),
                  ),
                  Text('${grouped[category]!.length}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      )),
                  const SizedBox(width: 4),
                  Icon(Icons.edit_outlined,
                      size: 14, color: colorScheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
          // 条目列表
          for (final entry in grouped[category]!)
            _buildEntryItem(context, entry),
        ],
      ],
    );
  }

  Widget _buildEntryItem(BuildContext context, ZipPreviewEntry entry) {
    final theme = Theme.of(context);
    final index = _entries!.indexOf(entry);

    return ListTile(
      dense: true,
      leading: GestureDetector(
        onTap: () => _toggleEntry(index),
        child: Icon(
          entry.selected
              ? Icons.check_box
              : Icons.check_box_outline_blank,
          size: 20,
          color: entry.selected
              ? Theme.of(context).colorScheme.primary
              : null,
        ),
      ),
      title: Text(
        entry.fileName.replaceAll(RegExp(r'\.cube$', caseSensitive: false), ''),
        style: theme.textTheme.bodyMedium,
      ),
      trailing: GestureDetector(
        onTap: () => _editEntryCategory(entry),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(entry.userCategory,
              style: theme.textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )),
        ),
      ),
    );
  }
}
