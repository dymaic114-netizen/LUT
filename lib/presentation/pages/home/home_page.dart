import 'dart:io';

import 'package:camera_param_carrier/application/providers/backup_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_filter_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/presentation/widgets/preset_card_widget.dart';
import 'package:camera_param_carrier/presentation/widgets/tag_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const _tabs = [
    _TabConfig(label: '全部', type: null),
    _TabConfig(label: 'Manual', type: PresetType.manual),
    _TabConfig(label: 'Style', type: PresetType.style),
  ];

  bool _selectionMode = false;
  final _selectedUuids = <String>{};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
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
    final type = _tabs[_tabController.index].type;
    ref.read(presetFilterProvider.notifier).setTypeFilter(type);
  }

  void _enterSelection(PresetCard card) {
    setState(() {
      _selectionMode = true;
      _selectedUuids.add(card.uuid);
    });
  }

  void _toggleSelection(PresetCard card) {
    setState(() {
      if (_selectedUuids.contains(card.uuid)) {
        _selectedUuids.remove(card.uuid);
        if (_selectedUuids.isEmpty) _selectionMode = false;
      } else {
        _selectedUuids.add(card.uuid);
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
        title: const Text('删除预设'),
        content: Text('确定删除选中的 $count 个预设？此操作不可撤销。'),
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

    await ref
        .read(presetBatchDeleteProvider.notifier)
        .deleteAll(_selectedUuids.toList());

    _exitSelection();
  }

  void _selectAll(List<PresetCard> presets) {
    setState(() {
      for (final p in presets) {
        _selectedUuids.add(p.uuid);
      }
    });
  }

  void _compareSelected() {
    final query = _selectedUuids.map((u) => 'uuid=$u').join('&');
    context.push('/param-compare?$query');
    _exitSelection();
  }

  Future<void> _navigateToXiaomiImport(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final guided = prefs.getBool('xiaomi_import_guided') ?? false;

    if (!guided && mounted) {
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('小米预设导入'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('支持导入小米/Redmi 相机的预设包（ZIP 格式）。'),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                  SizedBox(width: 6),
                  Text('Style 风格预设 (.zip)'),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                  SizedBox(width: 6),
                  Text('Manual 参数预设 (.zip)'),
                ],
              ),
              SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 16, color: Colors.green),
                  SizedBox(width: 6),
                  Text('批量选择，一次导入多个'),
                ],
              ),
              SizedBox(height: 12),
              Text('操作：选择 ZIP → 预览参数 → 确认导入',
                  style: TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('知道了'),
            ),
          ],
        ),
      );
      await prefs.setBool('xiaomi_import_guided', true);
    }

    if (mounted) context.push('/xiaomi-import');
  }

  @override
  Widget build(BuildContext context) {
    final presetListAsync = ref.watch(presetListProvider);
    final tagsAsync = ref.watch(presetTagsProvider);
    final filter = ref.watch(presetFilterProvider);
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
              : const Text('摄影参数搬运工'),
          actions: _selectionMode
              ? [
                  TextButton(
                    onPressed: () {
                      presetListAsync.whenData(
                          (p) => _selectAll(p));
                    },
                    child: const Text('全选'),
                  ),
                  IconButton(
                    onPressed: _selectedUuids.isNotEmpty
                        ? _deleteSelected
                        : null,
                    icon: Icon(Icons.delete_outline,
                        color: _selectedUuids.isNotEmpty
                            ? colorScheme.error
                            : null),
                    tooltip: '删除',
                  ),
                  if (_selectedUuids.length >= 2)
                    IconButton(
                      onPressed: _compareSelected,
                      icon: const Icon(Icons.compare_outlined),
                      tooltip: '对比',
                    ),
                  IconButton(
                    onPressed: _exitSelection,
                    icon: const Icon(Icons.close),
                    tooltip: '取消',
                  ),
                ]
              : [
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'param_search':
                          context.push('/param-search');
                        case 'param_stats':
                          context.push('/param-stats');
                        case 'lut_library':
                          context.push('/lut-library');
                        case 'import':
                          _navigateToXiaomiImport(context);
                        case 'export_light':
                          ref
                              .read(backupExportProvider.notifier)
                              .exportLightweight();
                        case 'export_full':
                          ref
                              .read(backupExportProvider.notifier)
                              .exportFull();
                        case 'import_backup':
                          ref
                              .read(backupImportProvider.notifier)
                              .importBackup();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'param_search',
                        child: Row(
                          children: [
                            Icon(Icons.search_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('参数搜索'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'param_stats',
                        child: Row(
                          children: [
                            Icon(Icons.bar_chart_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('拍摄统计'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'lut_library',
                        child: Row(
                          children: [
                            Icon(Icons.palette_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('LUT 滤镜库'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'import',
                        child: Row(
                          children: [
                            Icon(Icons.folder_zip_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('小米预设导入'),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'export_light',
                        child: Row(
                          children: [
                            Icon(Icons.data_object_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('导出备份 (JSON)'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'export_full',
                        child: Row(
                          children: [
                            Icon(Icons.archive_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('导出完整备份 (ZIP)'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'import_backup',
                        child: Row(
                          children: [
                            Icon(Icons.file_upload_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('导入备份'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
          bottom: TabBar(
            controller: _tabController,
            tabs: _tabs.map((t) => Tab(text: t.label)).toList(),
          ),
        ),
        body: Column(
          children: [
            const SizedBox(height: 8),
            tagsAsync.when(
              data: (tags) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TagChipBar(
                  availableTags: tags,
                  selectedTags: filter.tagFilters,
                  onChanged: (selected) {
                    ref
                        .read(presetFilterProvider.notifier)
                        .setTagFilters(selected);
                  },
                ),
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: presetListAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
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
                      Text(
                        '加载失败',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        error.toString(),
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: () =>
                            ref.invalidate(presetListProvider),
                        child: const Text('重试'),
                      ),
                    ],
                  ),
                ),
                data: (presets) => presets.isEmpty
                    ? _EmptyState(onExtract: () => context.push('/extract'))
                    : _PresetGrid(
                        presets: presets,
                        selectionMode: _selectionMode,
                        selectedUuids: _selectedUuids,
                        onTap: _selectionMode
                            ? _toggleSelection
                            : (p) =>
                                context.push('/preset/${p.uuid}'),
                        onLongPress: _selectionMode
                            ? _toggleSelection
                            : _enterSelection,
                      ),
              ),
            ),
          ],
        ),
        floatingActionButton: _selectionMode
            ? null
            : FloatingActionButton(
                onPressed: () => context.push('/extract'),
                child: const Icon(Icons.add),
              ),
      ),
    );
  }
}

class _PresetGrid extends StatelessWidget {
  const _PresetGrid({
    required this.presets,
    required this.selectionMode,
    required this.selectedUuids,
    required this.onTap,
    required this.onLongPress,
  });

  final List<PresetCard> presets;
  final bool selectionMode;
  final Set<String> selectedUuids;
  final ValueChanged<PresetCard> onTap;
  final ValueChanged<PresetCard> onLongPress;

  /// Estimate card height based on whether it has an image.
  /// Cards with images get varied heights for waterfall effect.
  double _cellHeight(PresetCard preset) {
    final hasImage = _hasImage(preset);
    if (!hasImage) return 120; // Short card for no-image presets
    // Alternate between taller and shorter for visual variety
    final index = presets.indexOf(preset);
    return index.isEven ? 220.0 : 280.0;
  }

  bool _hasImage(PresetCard preset) {
    if (preset.thumbnailPath != null &&
        File(preset.thumbnailPath!).existsSync()) {
      return true;
    }
    if (preset.sampleImagePath != null &&
        File(preset.sampleImagePath!).existsSync()) {
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 80),
      crossAxisCount: 2,
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      itemCount: presets.length,
      itemBuilder: (context, index) {
        final preset = presets[index];
        final selected = selectedUuids.contains(preset.uuid);
        final height = _cellHeight(preset);
        return SizedBox(
          height: height,
          child: PresetCardWidget(
            key: ValueKey(preset.uuid),
            preset: preset,
            isSelected: selected,
            selectionMode: selectionMode,
            onTap: onTap,
            onLongPress: onLongPress,
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onExtract});

  final VoidCallback onExtract;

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
              Icons.photo_library_outlined,
              size: 64,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              '从相册选择照片创建第一个预设',
              style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.tonal(
              onPressed: onExtract,
              child: const Text('开始提取'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabConfig {
  const _TabConfig({required this.label, required this.type});

  final String label;
  final PresetType? type;
}
