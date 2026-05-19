import 'package:camera_param_carrier/application/providers/backup_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_filter_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/presentation/widgets/preset_card_widget.dart';
import 'package:camera_param_carrier/presentation/widgets/tag_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('摄影参数搬运工'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'import':
                  _navigateToXiaomiImport(context);
                case 'export_light':
                  ref.read(backupExportProvider.notifier).exportLightweight();
                case 'export_full':
                  ref.read(backupExportProvider.notifier).exportFull();
                case 'import_backup':
                  ref.read(backupImportProvider.notifier).importBackup();
              }
            },
            itemBuilder: (context) => [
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
                      onPressed: () => ref.invalidate(presetListProvider),
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
              data: (presets) => presets.isEmpty
                  ? _EmptyState(onExtract: () => context.push('/extract'))
                  : _PresetGrid(presets: presets),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/extract'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _PresetGrid extends StatelessWidget {
  const _PresetGrid({required this.presets});

  final List<PresetCard> presets;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.72,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: presets.length,
      itemBuilder: (context, index) {
        final preset = presets[index];
        return PresetCardWidget(
          key: ValueKey(preset.uuid),
          preset: preset,
          onTap: (_) => context.push('/preset/${preset.uuid}'),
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
