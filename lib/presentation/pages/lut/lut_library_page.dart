import 'dart:io';

import 'package:camera_param_carrier/application/providers/lut_provider.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LutLibraryPage extends ConsumerStatefulWidget {
  const LutLibraryPage({super.key});

  @override
  ConsumerState<LutLibraryPage> createState() => _LutLibraryPageState();
}

class _LutLibraryPageState extends ConsumerState<LutLibraryPage> {
  String _searchQuery = '';
  String? _selectedCategory;
  bool _selectionMode = false;
  final _selectedUuids = <String>{};
  bool _isGridView = true;
  final _expandedCategories = <String>{};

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
        title: const Text('删除 LUT'),
        content: Text('确定删除选中的 $count 个 LUT？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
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
      '电影',
      '胶片',
      '日系',
      '黑白',
      '复古',
      '未分类',
    }.toList()
      ..sort();

    final newCategory = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('选择分类'),
        children: allCategories
            .map((cat) => SimpleDialogOption(
                  onPressed: () => Navigator.of(ctx).pop(cat),
                  child: Text(cat),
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
    await ref.read(lutImportProvider.notifier).importFromFiles();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('导入完成')),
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

    // Tab/category filter
    if (_selectedCategory == '__favorite__') {
      filtered = filtered.where((i) => i.isFavorite).toList();
    } else if (_selectedCategory != null) {
      filtered = filtered.where((i) => i.category == _selectedCategory).toList();
    }

    // Search
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((i) =>
              i.name.toLowerCase().contains(_searchQuery) ||
              (i.author?.toLowerCase().contains(_searchQuery) ?? false))
          .toList();
    }

    // Favorites pinned to top, rest by createdAt desc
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
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final categoryItems = grouped[category]!;
        final isExpanded = _expandedCategories.contains(category);

        return Column(
          children: [
            ListTile(
              dense: true,
              leading: Icon(isExpanded ? Icons.folder_open : Icons.folder),
              title: Text(category,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: Text('${categoryItems.length}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      )),
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedCategories.remove(category);
                  } else {
                    _expandedCategories.add(category);
                  }
                });
              },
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
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_selectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selectionMode) _exitSelection();
      },
      child: Scaffold(
        appBar: AppBar(
          title: _selectionMode
              ? Text('已选择 ${_selectedUuids.length} 项')
              : const Text('LUT 滤镜库'),
          actions: _selectionMode
              ? [
                  IconButton(
                    onPressed: () {
                      final items = lutListAsync.valueOrNull ?? [];
                      final filtered = _filteredItems(items);
                      _toggleSelectAll(filtered);
                    },
                    icon: const Icon(Icons.select_all),
                    tooltip: '全选',
                  ),
                  IconButton(
                    onPressed: _batchChangeCategory,
                    icon: const Icon(Icons.folder_outlined),
                    tooltip: '批量改分类',
                  ),
                  IconButton(
                    onPressed: _selectedUuids.isNotEmpty ? _deleteSelected : null,
                    icon: Icon(Icons.delete_outline,
                        color: _selectedUuids.isNotEmpty ? colorScheme.error : null),
                    tooltip: '删除',
                  ),
                  IconButton(
                    onPressed: _exportSelected,
                    icon: const Icon(Icons.archive_outlined),
                    tooltip: '导出 ZIP',
                  ),
                  IconButton(
                    onPressed: _exitSelection,
                    icon: const Icon(Icons.close),
                    tooltip: '取消',
                  ),
                ]
              : [
                  IconButton(
                    onPressed: () => setState(() => _isGridView = !_isGridView),
                    icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
                    tooltip: _isGridView ? '列表视图' : '网格视图',
                  ),
                  IconButton(
                    onPressed: _importLut,
                    icon: const Icon(Icons.file_upload_outlined),
                    tooltip: '导入 LUT',
                  ),
                ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('全部'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: 6),
                  FilterChip(
                    label: const Text('收藏'),
                    selected: _selectedCategory == '__favorite__',
                    onSelected: (_) => setState(() => _selectedCategory = '__favorite__'),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: categoriesAsync.when(
                      data: (categories) {
                        if (categories.isEmpty) return const SizedBox.shrink();
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: categories
                                .where((c) => c != '未分类')
                                .map((cat) => Padding(
                                      padding: const EdgeInsets.only(right: 6),
                                      child: FilterChip(
                                        label: Text(cat),
                                        selected: _selectedCategory == cat,
                                        onSelected: (_) =>
                                            setState(() => _selectedCategory = cat),
                                      ),
                                    ))
                                .toList(),
                          ),
                        );
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                decoration: InputDecoration(
                  hintText: '搜索 LUT...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
                onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: lutListAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, size: 48, color: colorScheme.error),
                      const SizedBox(height: 12),
                      Text('加载失败', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: () => ref.invalidate(lutListProvider),
                        child: const Text('重试'),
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
            : FloatingActionButton(
                onPressed: _importLut,
                child: const Icon(Icons.add),
              ),
      ),
    );
  }
}

// ── Grid view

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
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 0.82,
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
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(
                      color: Theme.of(context).colorScheme.primary, width: 2)
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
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
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 28, 10, 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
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
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (item.isFavorite)
                              const Icon(Icons.star,
                                  size: 14, color: Colors.amber),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.category} · ${item.lutSize}³',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                if (selectionMode)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: selected
                          ? Icon(Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                              size: 24)
                          : Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.radio_button_unchecked,
                                  color: Colors.white.withValues(alpha: 0.7),
                                  size: 24),
                            ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context, LutItem item) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.palette_outlined,
            size: 36,
            color: Theme.of(context)
                .colorScheme
                .onSurfaceVariant
                .withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              item.name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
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
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: items.length,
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

// ── List tile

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
    final colorScheme = Theme.of(context).colorScheme;
    final hasThumb = item.thumbnailPath != null &&
        File(item.thumbnailPath!).existsSync();
    final hasPreview = item.previewPath != null &&
        File(item.previewPath!).existsSync();

    return ListTile(
      leading: SizedBox(
        width: 48,
        height: 48,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: hasThumb
              ? Image.file(File(item.thumbnailPath!), fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _placeholder(colorScheme))
              : hasPreview
                  ? Image.file(File(item.previewPath!), fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _placeholder(colorScheme))
                  : _placeholder(colorScheme),
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(item.name,
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (item.isFavorite)
            const Icon(Icons.star, size: 14, color: Colors.amber),
        ],
      ),
      subtitle: Text('${item.category} · ${item.lutSize}³'),
      trailing: selectionMode
          ? Checkbox(
              value: selected,
              onChanged: (_) => onTap(item),
            )
          : null,
      selected: selectionMode && selected,
      onTap: () => onTap(item),
      onLongPress: () => onLongPress(item),
    );
  }

  Widget _placeholder(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHigh,
      child: Icon(Icons.palette_outlined,
          size: 24, color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4)),
    );
  }
}

// ── Empty state

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onImport});

  final VoidCallback onImport;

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
              Icons.palette_outlined,
              size: 64,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              '导入第一个 LUT 滤镜',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '支持 .cube 文件和 ZIP 批量导入',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.tonal(
              onPressed: onImport,
              child: const Text('导入 LUT'),
            ),
          ],
        ),
      ),
    );
  }
}
