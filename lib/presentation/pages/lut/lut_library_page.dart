import 'dart:io';

import 'package:camera_param_carrier/application/providers/lut_provider.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';

class LutLibraryPage extends ConsumerStatefulWidget {
  const LutLibraryPage({super.key});

  @override
  ConsumerState<LutLibraryPage> createState() => _LutLibraryPageState();
}

class _LutLibraryPageState extends ConsumerState<LutLibraryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _searchQuery = '';
  bool _selectionMode = false;
  final _selectedUuids = <String>{};
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    setState(() {
      if (_tabController.index == 0) {
        _selectedCategory = null;
      } else if (_tabController.index == 1) {
        _selectedCategory = '__favorite__';
      }
    });
  }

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
                    onPressed: _selectedUuids.isNotEmpty ? _deleteSelected : null,
                    icon: Icon(Icons.delete_outline,
                        color: _selectedUuids.isNotEmpty
                            ? colorScheme.error
                            : null),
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
                    onPressed: _importLut,
                    icon: const Icon(Icons.file_upload_outlined),
                    tooltip: '导入 LUT',
                  ),
                ],
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: '全部'),
              Tab(text: '收藏'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Search bar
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
            // Category chips
            categoriesAsync.when(
              data: (categories) {
                if (categories.isEmpty || categories.length <= 1) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Wrap(
                    spacing: 6,
                    children: [
                      FilterChip(
                        label: const Text('全部分类'),
                        selected: _selectedCategory == null,
                        onSelected: (_) => setState(() => _selectedCategory = null),
                      ),
                      ...categories.map((cat) => FilterChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      )),
                    ],
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 4),
            // LUT grid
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
                  var filtered = items;
                  if (_selectedCategory == '__favorite__') {
                    filtered = filtered.where((i) => i.isFavorite).toList();
                  } else if (_selectedCategory != null) {
                    filtered = filtered.where((i) => i.category == _selectedCategory).toList();
                  }
                  if (_searchQuery.isNotEmpty) {
                    filtered = filtered.where((i) =>
                        i.name.toLowerCase().contains(_searchQuery) ||
                        (i.author?.toLowerCase().contains(_searchQuery) ?? false),
                    ).toList();
                  }

                  if (filtered.isEmpty) return _EmptyState(onImport: _importLut);
                  return _LutGrid(
                    items: filtered,
                    selectionMode: _selectionMode,
                    selectedUuids: _selectedUuids,
                    onTap: _selectionMode
                        ? _toggleSelection
                        : (item) => context.push('/lut/${item.uuid}'),
                    onLongPress: _selectionMode ? _toggleSelection : _enterSelection,
                  );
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
    return MasonryGridView.count(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 80),
      crossAxisCount: 2,
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final selected = selectedUuids.contains(item.uuid);
        final hasPreview = item.previewPath != null && File(item.previewPath!).existsSync();

        return GestureDetector(
          onTap: () => onTap(item),
          onLongPress: () => onLongPress(item),
          child: Container(
            height: hasPreview ? 220.0 : 140.0,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
                  : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                hasPreview
                    ? Image.file(
                        File(item.previewPath!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _buildPlaceholder(context),
                      )
                    : _buildPlaceholder(context),
                // Bottom overlay
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 24, 10, 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.6)],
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
                              const Icon(Icons.star, size: 14, color: Colors.amber),
                          ],
                        ),
                        if (item.author != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            '${item.author} · ${item.lutSize}³',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 10,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                // Selection indicator
                if (selectionMode)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: selected
                          ? Icon(Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary, size: 24)
                          : Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.radio_button_unchecked,
                                  color: Colors.white.withValues(alpha: 0.7), size: 24),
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

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.palette_outlined,
            size: 36,
            color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          Text(
            items.isNotEmpty ? items.first.name : '',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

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
