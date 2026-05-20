import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/application/providers/lut_provider.dart';
import 'package:camera_param_carrier/data/services/lut_parser.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:camera_param_carrier/presentation/widgets/before_after_slider.dart';
import 'package:camera_param_carrier/presentation/widgets/lut_preview_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

class LutPreviewPage extends ConsumerStatefulWidget {
  const LutPreviewPage({super.key, required this.uuid});

  final String uuid;

  @override
  ConsumerState<LutPreviewPage> createState() => _LutPreviewPageState();
}

class _LutPreviewPageState extends ConsumerState<LutPreviewPage> {
  ui.Image? _sourceImage;
  ui.Image? _lutTexture;
  int? _lutSize;
  bool _loadingLut = false;
  String? _lutError;
  bool _showSlider = true;

  @override
  void dispose() {
    _sourceImage?.dispose();
    _lutTexture?.dispose();
    super.dispose();
  }

  Future<void> _loadLutPreview(LutItem item) async {
    if (item.previewPath == null && item.cubeFilePath.isEmpty) return;

    setState(() => _loadingLut = true);
    try {
      final samplePath = item.previewPath;
      if (samplePath == null || !File(samplePath).existsSync()) {
        setState(() {
          _loadingLut = false;
          _lutError = '无预览图';
        });
        return;
      }

      final sourceBytes = await File(samplePath).readAsBytes();
      final sourceCodec =
          await ui.instantiateImageCodec(sourceBytes, targetWidth: 1080);
      final sourceFrame = await sourceCodec.getNextFrame();
      _sourceImage = sourceFrame.image;

      final result = await LutParser.parseCubeFileToTexture(item.cubeFilePath);
      _lutTexture = result.texture;
      _lutSize = result.size;
    } catch (e) {
      _lutError = e.toString();
    } finally {
      if (mounted) setState(() => _loadingLut = false);
    }
  }

  Future<void> _changePreviewImage(LutItem item) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
    );
    if (xFile == null) return;

    await ref
        .read(lutDetailProvider(widget.uuid).notifier)
        .generatePreview(xFile.path);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('预览图已更新')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(lutDetailProvider(widget.uuid));
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('LUT 预览')),
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: colorScheme.error),
              const SizedBox(height: 12),
              Text('加载失败', style: theme.textTheme.titleMedium),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(lutDetailProvider(widget.uuid)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
        data: (item) {
          if (item == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined, size: 48,
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                  const SizedBox(height: 12),
                  Text('LUT 不存在', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () => context.go('/lut-library'),
                    child: const Text('返回 LUT 库'),
                  ),
                ],
              ),
            );
          }

          return _buildContent(context, item);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, LutItem item) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LUT preview area
          if (item.previewPath != null && File(item.previewPath!).existsSync())
            _LutPreviewSection(
              item: item,
              loading: _loadingLut,
              error: _lutError,
              sourceImage: _sourceImage,
              lutTexture: _lutTexture,
              lutSize: _lutSize,
              showSlider: _showSlider,
              onToggleSlider: () => setState(() => _showSlider = !_showSlider),
              onLoadLut: () => _loadLutPreview(item),
            )
          else
            SizedBox(
              height: 260,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.palette_outlined, size: 48,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4)),
                    const SizedBox(height: 8),
                    Text('暂无预览图', style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    )),
                  ],
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + favorite
                Row(
                  children: [
                    Expanded(
                      child: Text(item.name, style: theme.textTheme.headlineSmall),
                    ),
                    IconButton(
                      onPressed: () => ref
                          .read(lutDetailProvider(widget.uuid).notifier)
                          .toggleFavorite(),
                      icon: Icon(
                        item.isFavorite ? Icons.star : Icons.star_outline,
                        color: item.isFavorite ? Colors.amber : null,
                      ),
                    ),
                  ],
                ),

                // Metadata
                if (item.author != null || item.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (item.author != null) item.author!,
                      '${item.lutSize}³',
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (item.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.description!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],

                // Category
                const SizedBox(height: 8),
                Chip(
                  label: Text(item.category),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),

                const SizedBox(height: 16),

                // Action buttons
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _changePreviewImage(item),
                      icon: const Icon(Icons.image_outlined, size: 18),
                      label: const Text('更换预览图'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _exportCube(item),
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('导出 .cube'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _deleteLut(item),
                      icon: Icon(Icons.delete_outline, size: 18, color: colorScheme.error),
                      label: Text('删除', style: TextStyle(color: colorScheme.error)),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportCube(LutItem item) async {
    final file = File(item.cubeFilePath);
    if (!await file.exists()) return;
    await Share.shareXFiles([XFile(item.cubeFilePath)], text: item.name);
  }

  Future<void> _deleteLut(LutItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除 LUT'),
        content: Text('确定要删除"${item.name}"吗？此操作不可撤销。'),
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

    await ref.read(lutDetailProvider(widget.uuid).notifier).deleteItem();
    if (mounted) context.go('/lut-library');
  }
}

class _LutPreviewSection extends StatelessWidget {
  const _LutPreviewSection({
    required this.item,
    required this.loading,
    this.error,
    this.sourceImage,
    this.lutTexture,
    this.lutSize,
    required this.showSlider,
    required this.onToggleSlider,
    required this.onLoadLut,
  });

  final LutItem item;
  final bool loading;
  final String? error;
  final ui.Image? sourceImage;
  final ui.Image? lutTexture;
  final int? lutSize;
  final bool showSlider;
  final VoidCallback onToggleSlider;
  final VoidCallback onLoadLut;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 260,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null || sourceImage == null || lutTexture == null || lutSize == null) {
      return SizedBox(
        height: 260,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('LUT 加载失败',
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: onLoadLut,
                child: const Text('重试'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
          child: showSlider
              ? BeforeAfterSlider(
                  beforeWidget: RawImage(image: sourceImage!, fit: BoxFit.cover),
                  afterWidget: LutPreviewWidget(
                    sourceImage: sourceImage!,
                    lutTexture: lutTexture!,
                    lutSize: lutSize!,
                  ),
                )
              : LutPreviewWidget(
                  sourceImage: sourceImage!,
                  lutTexture: lutTexture!,
                  lutSize: lutSize!,
                ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(Icons.palette_outlined, size: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Text('LUT 预览', style: Theme.of(context).textTheme.labelSmall),
              const Spacer(),
              TextButton.icon(
                onPressed: onToggleSlider,
                icon: Icon(
                    showSlider ? Icons.image_outlined : Icons.compare_outlined,
                    size: 14),
                label: Text(showSlider ? '单独预览' : '滑动对比',
                    style: const TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
