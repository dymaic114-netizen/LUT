import 'dart:io';

import 'package:camera_param_carrier/application/providers/lut_provider.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class LutLibraryPage extends ConsumerStatefulWidget {
  const LutLibraryPage({super.key});

  @override
  ConsumerState<LutLibraryPage> createState() => _LutLibraryPageState();
}

class _LutLibraryPageState extends ConsumerState<LutLibraryPage>
    with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String? _selectedCategory;
  bool _selectionMode = false;
  final _selectedUuids = <String>{};
  bool _isGridView = true;
  final _expandedCategories = <String>{};
  late final AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..forward();
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  // ── Selection

  void _enterSelection(LutItem item) {
    setState(() {
      _selectionMode = true;
      _selectedUuids.add(item.uuid);
    });
  }

  void _toggleSelection(LutItem item) {
    setState(() {
      if (_selectedUuids.contains(item.uuid)) {
        _selectedUuids.remove(item.uuid);
        if (_selectedUuids.isEmpty) _selectionMode = false;
      } else {
        _selectedUuids.add(item.uuid);
      }
    });
  }

  void _exitSelection() {
    setState(() {
      _selectionMode = false;
      _selectedUuids.clear();
    });
  }

  void _toggleSelectAll(List<LutItem> allItems) {
    final allSelected = _selectedUuids.length == allItems.length &&
        allItems.every((i) => _selectedUuids.contains(i.uuid));
    setState(() {
      if (allSelected) {
        _selectedUuids.clear();
        _selectionMode = false;
      } else {
        _selectedUuids
          ..clear()
          ..addAll(allItems.map((i) => i.uuid));
      }
    });
  }

  // ── Batch actions

  Future<void> _deleteSelected() async {
    final count = _selectedUuids.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text('删除', style: Theme.of(ctx).textTheme.titleLarge),
        content: Text('确定删除 $count 个 LUT？不可撤销。',
            style: Theme.of(ctx).textTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF453A)),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final repository = ref.read(lutRepositoryProvider);
    await repository.deleteAll(_selectedUuids.toList());
    ref.invalidate(lutListProvider);
    ref.invalidate(lutCategoriesProvider);
    _exitSelection();
  }

  Future<void> _batchChangeCategory() async {
    final categories = ref.read(lutCategoriesProvider).valueOrNull ?? [];
    final allCategories = {
      ...categories,
      '电影', '胶片', '日系', '黑白', '复古', '未分类',
    }.toList()..sort();

    final newCategory = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text('选择分类', style: Theme.of(ctx).textTheme.titleLarge),
        children: allCategories
            .map((cat) => SimpleDialogOption(
                  onPressed: () => Navigator.of(ctx).pop(cat),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(cat, style: Theme.of(ctx).textTheme.bodyLarge),
                  ),
                ))
            .toList(),
      ),
    );

    if (newCategory == null || !mounted) return;

    final repository = ref.read(lutRepositoryProvider);
    final allItems = ref.read(lutListProvider).valueOrNull ?? [];
    for (final item in allItems) {
      if (_selectedUuids.contains(item.uuid)) {
        await repository.update(item.copyWith(category: newCategory));
      }
    }
    ref.invalidate(lutListProvider);
    ref.invalidate(lutCategoriesProvider);
    _exitSelection();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('分类已更新')),
      );
    }
  }

  Future<void> _importLut() async {
    final items = await ref.read(lutImportProvider.notifier).importFromFiles();
    if (mounted && items.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('成功导入 ${items.length} 个 LUT')),
      );
    }
  }

  Future<void> _exportSelected() async {
    final lutListAsync = ref.read(lutListProvider);
    final items = lutListAsync.valueOrNull ?? [];
    final selected = items.where((i) => _selectedUuids.contains(i.uuid)).toList();
    if (selected.isEmpty) return;

    await ref.read(lutExportProvider.notifier).exportAsZip(selected);
    _exitSelection();
  }

  // ── Filter & sort

  List<LutItem> _filteredItems(List<LutItem> items) {
    var filtered = items;

    if (_selectedCategory == '__favorite__') {
      filtered = filtered.where((i) => i.isFavorite).toList();
    } else if (_selectedCategory != null) {
      filtered = filtered.where((i) => i.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((i) =>
              i.name.toLowerCase().contains(_searchQuery) ||
              (i.author?.toLowerCase().contains(_searchQuery) ?? false))
          .toList();
    }

    filtered.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });

    return filtered;
  }

  // ── List view

  Widget _buildListView(List<LutItem> items) {
    if (_selectedCategory == null) {
      return _buildGroupedList(items);
    }
    return _LutList(
      items: items,
      selectionMode: _selectionMode,
      selectedUuids: _selectedUuids,
      onTap: _selectionMode ? _toggleSelection : (item) => context.push('/lut/${item.uuid}'),
      onLongPress: _selectionMode ? _toggleSelection : _enterSelection,
    );
  }

  Widget _buildGroupedList(List<LutItem> items) {
    final grouped = <String, List<LutItem>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    final categories = grouped.keys.toList()..sort();

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final categoryItems = grouped[category]!;
        final isExpanded = _expandedCategories.contains(category);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Group header
            GestureDetector(
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedCategories.remove(category);
                  } else {
                    _expandedCategories.add(category);
                  }
                });
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    AnimatedRotation(
                      turns: isExpanded ? 0.0 : -0.25,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.chevron_right,
                          size: 18, color: Color(0xFF8E8E93)),
                    ),
                    const SizedBox(width: 6),
                    Text(category,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: const Color(0xFFAEAEB2),
                            )),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: const Color(0xFF242424),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text('${categoryItems.length}',
                          style: Theme.of(context).textTheme.labelSmall),
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded)
              for (final item in categoryItems)
                _LutListTile(
                  item: item,
                  selected: _selectedUuids.contains(item.uuid),
                  selectionMode: _selectionMode,
                  onTap: _selectionMode ? _toggleSelection : (i) => context.push('/lut/${i.uuid}'),
                  onLongPress: _selectionMode ? _toggleSelection : _enterSelection,
                ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(height: 0.5, thickness: 0.5),
            ),
          ],
        );
      },
    );
  }

  // ── Build

  @override
  Widget build(BuildContext context) {
    final lutListAsync = ref.watch(lutListProvider);
    final categoriesAsync = ref.watch(lutCategoriesProvider);

    return PopScope(
      canPop: !_selectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectionMode) _exitSelection();
      },
      child: Scaffold(
        appBar: AppBar(
          title: _selectionMode
              ? Text('已选择 ${_selectedUuids.length} 项',
                  style: const TextStyle(color: Color(0xFFFF6B00)))
              : const Text('LUT'),
          actions: _selectionMode
              ? [
                  _ActionButton(
                    icon: Icons.select_all_outlined,
                    onTap: () {
                      final items = lutListAsync.valueOrNull ?? [];
                      final filtered = _filteredItems(items);
                      _toggleSelectAll(filtered);
                    },
                  ),
                  _ActionButton(
                    icon: Icons.folder_outlined,
                    onTap: _batchChangeCategory,
                  ),
                  _ActionButton(
                    icon: Icons.delete_outline,
                    onTap: _selectedUuids.isNotEmpty ? _deleteSelected : null,
                    color: _selectedUuids.isNotEmpty
                        ? const Color(0xFFFF453A)
                        : null,
                  ),
                  _ActionButton(
                    icon: Icons.archive_outlined,
                    onTap: _exportSelected,
                  ),
                  _ActionButton(
                    icon: Icons.close,
                    onTap: _exitSelection,
                  ),
                ]
              : [
                  _ActionButton(
                    icon: _isGridView ? Icons.list_outlined : Icons.grid_view_outlined,
                    onTap: () => setState(() => _isGridView = !_isGridView),
                  ),
                ],
        ),
        body: Column(
          children: [
            // Category chips strip
            _CategoryStrip(
              selectedCategory: _selectedCategory,
              categoriesAsync: categoriesAsync,
              onCategoryChanged: (cat) => setState(() => _selectedCategory = cat),
            ),
            // Search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: '搜索',
                  prefixIcon: const Icon(Icons.search, size: 18,
                      color: Color(0xFF8E8E93)),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? GestureDetector(
                          onTap: () => setState(() => _searchQuery = ''),
                          child: const Icon(Icons.close, size: 16,
                              color: Color(0xFF8E8E93)),
                        )
                      : null,
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              ),
            ),
            // Content
            Expanded(
              child: lutListAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Color(0xFFFF6B00), strokeWidth: 2),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 40,
                          color: Color(0xFFFF453A)),
                      const SizedBox(height: 16),
                      Text('加载失败', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => ref.invalidate(lutListProvider),
                        child: const Text('重试',
                            style: TextStyle(color: Color(0xFFFF6B00))),
                      ),
                    ],
                  ),
                ),
                data: (items) {
                  final filtered = _filteredItems(items);
                  if (filtered.isEmpty) return _EmptyState(onImport: _importLut);
                  return _isGridView
                      ? _LutGrid(
                          items: filtered,
                          selectionMode: _selectionMode,
                          selectedUuids: _selectedUuids,
                          onTap: _selectionMode
                              ? _toggleSelection
                              : (item) => context.push('/lut/${item.uuid}'),
                          onLongPress: _selectionMode ? _toggleSelection : _enterSelection,
                        )
                      : _buildListView(filtered);
                },
              ),
            ),
          ],
        ),
        floatingActionButton: _selectionMode
            ? null
            : FadeTransition(
                opacity: _fabController,
                child: ScaleTransition(
                  scale: _fabController,
                  child: FloatingActionButton(
                    onPressed: _importLut,
                    child: const Icon(Icons.add, size: 28),
                  ),
                ),
              ),
      ),
    );
  }
}

// ── Action button (thin, precise, SU7 feel)

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 22, color: color),
      splashRadius: 18,
    );
  }
}

// ── Category strip

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({
    required this.selectedCategory,
    required this.categoriesAsync,
    required this.onCategoryChanged,
  });

  final String? selectedCategory;
  final AsyncValue<List<String>> categoriesAsync;
  final ValueChanged<String?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final textStyle = GoogleFonts.dmSans(
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _CategoryChip(
              label: '全部',
              selected: selectedCategory == null,
              textStyle: textStyle,
              onTap: () => onCategoryChanged(null),
            ),
            const SizedBox(width: 8),
            _CategoryChip(
              label: '收藏',
              selected: selectedCategory == '__favorite__',
              textStyle: textStyle,
              onTap: () => onCategoryChanged('__favorite__'),
              accent: true,
            ),
            ...categoriesAsync.when(
              data: (cats) => cats
                  .where((c) => c != '未分类')
                  .map((cat) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _CategoryChip(
                          label: cat,
                          selected: selectedCategory == cat,
                          textStyle: textStyle,
                          onTap: () => onCategoryChanged(cat),
                        ),
                      ))
                  .toList(),
              loading: () => <Widget>[],
              error: (_, _) => <Widget>[],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.textStyle,
    required this.onTap,
    this.accent = false,
  });

  final String label;
  final bool selected;
  final TextStyle textStyle;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? (accent
            ? const Color(0xFFFF6B00).withValues(alpha: 0.15)
            : const Color(0xFF242424))
        : const Color(0xFF1A1A1A);

    final fgColor = selected
        ? (accent
            ? const Color(0xFFFF6B00)
            : const Color(0xFFFAFAF5))
        : const Color(0xFF8E8E93);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: selected
              ? Border.all(
                  color: accent
                      ? const Color(0xFFFF6B00).withValues(alpha: 0.3)
                      : const Color(0xFF38383A),
                  width: 0.5)
              : null,
        ),
        child: Text(label, style: textStyle.copyWith(color: fgColor)),
      ),
    );
  }
}

// ── Grid view — edge-to-edge, no card borders, minimal overlay

class _LutGrid extends StatelessWidget {
  const _LutGrid({
    required this.items,
    required this.selectionMode,
    required this.selectedUuids,
    required this.onTap,
    required this.onLongPress,
  });

  final List<LutItem> items;
  final bool selectionMode;
  final Set<String> selectedUuids;
  final ValueChanged<LutItem> onTap;
  final ValueChanged<LutItem> onLongPress;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
        childAspectRatio: 0.85,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final selected = selectedUuids.contains(item.uuid);
        final hasThumb = item.thumbnailPath != null &&
            File(item.thumbnailPath!).existsSync();
        final hasPreview = item.previewPath != null &&
            File(item.previewPath!).existsSync();

        return GestureDetector(
          onTap: () => onTap(item),
          onLongPress: () => onLongPress(item),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image fills entire cell — no visible border
              if (hasThumb)
                Image.file(
                  File(item.thumbnailPath!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _buildPlaceholder(context, item),
                )
              else if (hasPreview)
                Image.file(
                  File(item.previewPath!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _buildPlaceholder(context, item),
                )
              else
                _buildPlaceholder(context, item),

              // Bottom info overlay — ultra-thin gradient
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 32, 12, 10),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC0D0D0D)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: GoogleFonts.dmSans(
                                color: const Color(0xFFFAFAF5),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.isFavorite)
                            const Icon(Icons.star_rounded,
                                size: 14, color: Color(0xFFFF6B00)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${item.category} · ${item.lutSize}³',
                        style: GoogleFonts.dmSans(
                          color: const Color(0xFF8E8E93),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),

              // Selection indicator — thin circle, no fill
              if (selectionMode)
                Positioned(
                  top: 8,
                  left: 8,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: selected
                        ? Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B00),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check_rounded,
                                size: 14, color: Color(0xFFFAFAF5)),
                          )
                        : Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: const Color(0xFF8E8E93)
                                      .withValues(alpha: 0.5),
                                  width: 1.5),
                            ),
                          ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context, LutItem item) {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.palette_outlined,
              size: 32,
              color: const Color(0xFF8E8E93).withValues(alpha: 0.3)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              item.name,
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF8E8E93),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── List view

class _LutList extends StatelessWidget {
  const _LutList({
    required this.items,
    required this.selectionMode,
    required this.selectedUuids,
    required this.onTap,
    required this.onLongPress,
  });

  final List<LutItem> items;
  final bool selectionMode;
  final Set<String> selectedUuids;
  final ValueChanged<LutItem> onTap;
  final ValueChanged<LutItem> onLongPress;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: Divider(height: 0.5, thickness: 0.5),
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return _LutListTile(
          item: item,
          selected: selectedUuids.contains(item.uuid),
          selectionMode: selectionMode,
          onTap: onTap,
          onLongPress: onLongPress,
        );
      },
    );
  }
}

// ── List tile — minimal, no leading icon border

class _LutListTile extends StatelessWidget {
  const _LutListTile({
    required this.item,
    required this.selected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
  });

  final LutItem item;
  final bool selected;
  final bool selectionMode;
  final ValueChanged<LutItem> onTap;
  final ValueChanged<LutItem> onLongPress;

  @override
  Widget build(BuildContext context) {
    final hasThumb = item.thumbnailPath != null &&
        File(item.thumbnailPath!).existsSync();
    final hasPreview = item.previewPath != null &&
        File(item.previewPath!).existsSync();

    return InkWell(
      onTap: () => onTap(item),
      onLongPress: () => onLongPress(item),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            // Thumbnail — soft rounded, no visible border
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 52,
                height: 52,
                child: hasThumb
                    ? Image.file(File(item.thumbnailPath!), fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _placeholder())
                    : hasPreview
                        ? Image.file(File(item.previewPath!), fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => _placeholder())
                        : _placeholder(),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFFAFAF5),
                            )),
                      ),
                      if (item.isFavorite)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: const Icon(Icons.star_rounded,
                              size: 15, color: Color(0xFFFF6B00)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('${item.category} · ${item.lutSize}³',
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF8E8E93),
                      )),
                ],
              ),
            ),
            if (selectionMode)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: selected
                      ? Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFF6B00),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded,
                              size: 12, color: Color(0xFFFAFAF5)),
                        )
                      : Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: const Color(0xFF8E8E93)
                                    .withValues(alpha: 0.4),
                                width: 1.5),
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF242424),
      child: const Icon(Icons.palette_outlined,
          size: 22, color: Color(0xFF8E8E93)),
    );
  }
}

// ── Empty state — generous whitespace, minimal

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.tune_rounded,
                size: 56,
                color: const Color(0xFF8E8E93).withValues(alpha: 0.25)),
            const SizedBox(height: 24),
            Text('LUT 滤镜库',
                style: GoogleFonts.dmSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -0.5,
                  color: const Color(0xFFFAFAF5),
                )),
            const SizedBox(height: 8),
            Text('导入 .cube 文件开始使用',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF8E8E93),
                )),
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: onImport,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFF6B00),
                side: const BorderSide(color: Color(0xFFFF6B00), width: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: Text('导入 LUT',
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
