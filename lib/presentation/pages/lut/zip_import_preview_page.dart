import 'package:camera_param_carrier/application/providers/lut_provider.dart';
import 'package:camera_param_carrier/domain/models/zip_preview_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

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
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text('修改分类', style: Theme.of(ctx).textTheme.titleLarge),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: GoogleFonts.dmSans(fontSize: 16, color: const Color(0xFFFAFAF5)),
          decoration: const InputDecoration(hintText: '分类名称'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF6B00)),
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
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text('修改 "${entry.fileName}" 的分类',
            style: GoogleFonts.dmSans(fontSize: 16, color: const Color(0xFFFAFAF5))),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: GoogleFonts.dmSans(fontSize: 16, color: const Color(0xFFFAFAF5)),
          decoration: const InputDecoration(hintText: '分类名称'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF6B00)),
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
    final zipName =
        widget.zipPath.split('/').last.replaceAll(RegExp(r'\.zip$'), '');

    return PopScope(
      canPop: !_importing,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D0D),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D0D0D),
          title: const Text('ZIP 导入'),
          actions: [
            if (_entries != null && !_importing)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton(
                  onPressed: _entries!.any((e) => e.selected) ? _doImport : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B00),
                    disabledBackgroundColor: const Color(0xFF242424),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: Text(
                    '导入 (${_entries!.where((e) => e.selected).length})',
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFFFF6B00), strokeWidth: 2))
            : _entries == null || _entries!.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.inbox_outlined, size: 40,
                            color: const Color(0xFF8E8E93).withValues(alpha: 0.4)),
                        const SizedBox(height: 12),
                        Text('ZIP 中未找到 .cube 文件',
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              color: const Color(0xFF8E8E93),
                            )),
                      ],
                    ),
                  )
                : _importing
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                                color: Color(0xFFFF6B00), strokeWidth: 2),
                            SizedBox(height: 16),
                            Text('正在导入…',
                                style: TextStyle(color: Color(0xFFAEAEB2))),
                          ],
                        ),
                      )
                    : _buildList(context, zipName),
      ),
    );
  }

  Widget _buildList(BuildContext context, String zipName) {
    final grouped = <String, List<ZipPreviewEntry>>{};
    for (final entry in _entries!) {
      grouped.putIfAbsent(entry.userCategory, () => []).add(entry);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              const Icon(Icons.archive_outlined,
                  size: 18, color: Color(0xFFFF6B00)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(zipName,
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFFAFAF5),
                    )),
              ),
              Text('${_entries!.length} 个 .cube',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    color: const Color(0xFF8E8E93),
                  )),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Divider(height: 0.5, thickness: 0.5),
        ),
        for (final category in grouped.keys) ...[
          GestureDetector(
            onTap: () => _editCategory(category),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _toggleGroup(category),
                    child: _Checkbox(
                      checked: grouped[category]!.every((e) => e.selected),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(category,
                        style: GoogleFonts.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFAEAEB2),
                        )),
                  ),
                  Text('${grouped[category]!.length}',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        color: const Color(0xFF8E8E93),
                      )),
                  const SizedBox(width: 4),
                  const Icon(Icons.edit_outlined,
                      size: 14, color: Color(0xFF8E8E93)),
                ],
              ),
            ),
          ),
          for (final entry in grouped[category]!)
            _EntryItem(
              entry: entry,
              onToggle: () => _toggleEntry(_entries!.indexOf(entry)),
              onEditCategory: () => _editEntryCategory(entry),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Divider(height: 0.5, thickness: 0.5),
          ),
        ],
      ],
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.checked});
  final bool checked;

  @override
  Widget build(BuildContext context) {
    if (checked) {
      return Container(
        width: 18,
        height: 18,
        decoration: const BoxDecoration(
          color: Color(0xFFFF6B00),
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        child: const Icon(Icons.check_rounded, size: 12, color: Color(0xFFFAFAF5)),
      );
    }
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(color: const Color(0xFF8E8E93).withValues(alpha: 0.4), width: 1.5),
      ),
    );
  }
}

class _EntryItem extends StatelessWidget {
  const _EntryItem({
    required this.entry,
    required this.onToggle,
    required this.onEditCategory,
  });

  final ZipPreviewEntry entry;
  final VoidCallback onToggle;
  final VoidCallback onEditCategory;

  @override
  Widget build(BuildContext context) {
    final name = entry.fileName.replaceAll(RegExp(r'\.cube$', caseSensitive: false), '');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        children: [
          GestureDetector(onTap: onToggle, child: _Checkbox(checked: entry.selected)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFFAFAF5),
                )),
          ),
          GestureDetector(
            onTap: onEditCategory,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF242424),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(entry.userCategory,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8E8E93),
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
