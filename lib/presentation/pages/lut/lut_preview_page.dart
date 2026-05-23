import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/application/providers/lut_provider.dart';
import 'package:camera_param_carrier/data/services/lut_parser.dart';
import 'package:camera_param_carrier/data/services/lut_renderer.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:camera_param_carrier/presentation/widgets/before_after_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

const int _kCardTargetWidth = 400;

class LutPreviewPage extends ConsumerStatefulWidget {
  const LutPreviewPage({super.key, required this.uuid});

  final String uuid;

  @override
  ConsumerState<LutPreviewPage> createState() => _LutPreviewPageState();
}

class _LutPreviewPageState extends ConsumerState<LutPreviewPage> {
  ui.Image? _originalImage;
  ui.Image? _lutRenderedImage;
  bool _loading = false;
  String? _error;
  bool _showSlider = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.listenManual(lutDetailProvider(widget.uuid), (prev, next) {
        next.whenData((item) {
          if (item != null && item.previewPath != null && _originalImage == null) {
            _loadPreview(item);
          }
        });
      });
      final current = ref.read(lutDetailProvider(widget.uuid));
      current.whenData((item) {
        if (item != null && item.previewPath != null && _originalImage == null) {
          _loadPreview(item);
        }
      });
    });
  }

  @override
  void dispose() {
    _originalImage?.dispose();
    _lutRenderedImage?.dispose();
    super.dispose();
  }

  Future<void> _loadPreview(LutItem item) async {
    if (item.cubeFilePath.isEmpty) return;

    setState(() => _loading = true);
    try {
      final previewPath = item.previewPath;
      if (previewPath == null || !File(previewPath).existsSync()) {
        setState(() {
          _loading = false;
          _error = '无预览图';
        });
        return;
      }

      // Load original image at native resolution
      final sourceBytes = await File(previewPath).readAsBytes();
      final codec = await ui.instantiateImageCodec(sourceBytes);
      final frame = await codec.getNextFrame();
      _originalImage = frame.image;

      // Parse LUT texture
      final lutResult = await LutParser.parseCubeFileToTexture(item.cubeFilePath);

      // Render LUT effect to image
      _lutRenderedImage = await LutRenderer.renderFromImages(
        sourceImage: _originalImage!,
        lutTexture: lutResult.texture,
        lutSize: lutResult.size,
      );

      lutResult.texture.dispose();

      // Save rendered LUT image as card thumbnail (scaled for card display)
      await _saveRenderedThumbnail(item);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveRenderedThumbnail(LutItem item) async {
    if (_lutRenderedImage == null) return;
    try {
      // Render at card-friendly resolution
      final ratio = _lutRenderedImage!.height / _lutRenderedImage!.width;
      final w = _kCardTargetWidth;
      final h = (w * ratio).round();

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      canvas.drawImageRect(
        _lutRenderedImage!,
        ui.Rect.fromLTWH(0, 0,
            _lutRenderedImage!.width.toDouble(),
            _lutRenderedImage!.height.toDouble()),
        ui.Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
      final picture = recorder.endRecording();
      final scaledImage = await picture.toImage(w, h);
      final byteData = await scaledImage.toByteData(format: ui.ImageByteFormat.png);
      scaledImage.dispose();

      if (byteData == null) return;

      final dir = await getApplicationDocumentsDirectory();
      final thumbsDir = Directory('${dir.path}/lut_thumbnails');
      if (!thumbsDir.existsSync()) await thumbsDir.create(recursive: true);
      final path = '${thumbsDir.path}/${item.uuid}_rendered.png';
      await File(path).writeAsBytes(byteData.buffer.asUint8List());

      await ref
          .read(lutDetailProvider(widget.uuid).notifier)
          .updateItem(item.copyWith(thumbnailPath: path));
    } catch (e) {
      debugPrint('渲染缩略图保存失败: $e');
    }
  }

  Future<void> _changePreviewImage(LutItem item) async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery);
    if (xFile == null) return;

    await ref
        .read(lutDetailProvider(widget.uuid).notifier)
        .generatePreview(xFile.path);

    final updated = ref.read(lutDetailProvider(widget.uuid)).value;
    if (updated != null && mounted) {
      _originalImage?.dispose();
      _lutRenderedImage?.dispose();
      _originalImage = null;
      _lutRenderedImage = null;
      _error = null;
      _loadPreview(updated);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('预览图已更新')),
      );
    }
  }

  Future<void> _exportCube(LutItem item) async {
    final file = File(item.cubeFilePath);
    if (!await file.exists()) return;
    await Share.shareXFiles([XFile(item.cubeFilePath)], text: item.name);
  }

  Future<void> _exportRenderedImage(LutItem item) async {
    if (_lutRenderedImage == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请先加载预览图')),
        );
      }
      return;
    }

    try {
      final byteData =
          await _lutRenderedImage!.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('编码失败');

      final tempDir = await getTemporaryDirectory();
      final exportPath = '${tempDir.path}/${item.name}_rendered.png';
      await File(exportPath).writeAsBytes(byteData.buffer.asUint8List());
      await Share.shareXFiles([XFile(exportPath)], text: '${item.name} 渲染图');
      try {
        await File(exportPath).delete();
      } catch (_) {}
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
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
    if (mounted) context.go('/');
  }

  Future<void> _showEditDialog(LutItem item) async {
    final nameController = TextEditingController(text: item.name);
    final scenariosController =
        TextEditingController(text: item.suitableScenarios ?? '');
    final theme = Theme.of(context);

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('编辑 LUT 信息'),
        content: SizedBox(
          width: MediaQuery.of(ctx).size.width * 0.85,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LUT 名称',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  )),
              const SizedBox(height: 4),
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '输入 LUT 名称',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Text('适合使用场景',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  )),
              const SizedBox(height: 4),
              TextField(
                controller: scenariosController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: '例：室内/日光环境，偏自然、清爽、现代感的影像风格',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;

    final newName = nameController.text.trim();
    final newScenarios = scenariosController.text.trim();
    if (newName.isEmpty) return;

    await ref.read(lutDetailProvider(widget.uuid).notifier).updateItem(
          item.copyWith(
            name: newName,
            suitableScenarios: newScenarios.isNotEmpty ? newScenarios : null,
          ),
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已保存')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(lutDetailProvider(widget.uuid));
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('LUT 预览'),
        actions: [
          detailAsync.maybeWhen(
            data: (item) => item != null
                ? PopupMenuButton<String>(
                    onSelected: (action) {
                      switch (action) {
                        case 'edit':
                          _showEditDialog(item);
                        case 'change_preview':
                          _changePreviewImage(item);
                        case 'export_cube':
                          _exportCube(item);
                        case 'export_rendered':
                          _exportRenderedImage(item);
                        case 'delete':
                          _deleteLut(item);
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('编辑信息'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'change_preview',
                        child: ListTile(
                          leading: Icon(Icons.image_outlined),
                          title: Text('更换预览图'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'export_cube',
                        child: ListTile(
                          leading: Icon(Icons.share_outlined),
                          title: Text('导出 .cube'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'export_rendered',
                        child: ListTile(
                          leading: Icon(Icons.photo_camera_outlined),
                          title: Text('导出渲染图'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline,
                              color: colorScheme.error),
                          title: Text('删除',
                              style: TextStyle(color: colorScheme.error)),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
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
                onPressed: () =>
                    ref.invalidate(lutDetailProvider(widget.uuid)),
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
                    onPressed: () => context.go('/'),
                    child: const Text('返回'),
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
          // LUT 预览区
          if (item.previewPath != null && File(item.previewPath!).existsSync())
            _LutPreviewSection(
              loading: _loading,
              error: _error,
              originalImage: _originalImage,
              lutRenderedImage: _lutRenderedImage,
              showSlider: _showSlider,
              onToggleSlider: () => setState(() => _showSlider = !_showSlider),
              onRetry: () => _loadPreview(item),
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
                    Text('暂无预览图',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        )),
                  ],
                ),
              ),
            ),

          // 信息区
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          )),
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
                const SizedBox(height: 12),
                Text('适合使用场景',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    )),
                const SizedBox(height: 4),
                Text(
                  item.suitableScenarios ?? '暂无描述',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LutPreviewSection extends StatelessWidget {
  const _LutPreviewSection({
    required this.loading,
    this.error,
    this.originalImage,
    this.lutRenderedImage,
    required this.showSlider,
    required this.onToggleSlider,
    required this.onRetry,
  });

  final bool loading;
  final String? error;
  final ui.Image? originalImage;
  final ui.Image? lutRenderedImage;
  final bool showSlider;
  final VoidCallback onToggleSlider;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (loading) {
      return const SizedBox(
        height: 260,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null ||
        originalImage == null ||
        lutRenderedImage == null) {
      return SizedBox(
        height: 260,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('LUT 加载失败', style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              FilledButton.tonal(onPressed: onRetry, child: const Text('重试')),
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
                  beforeWidget:
                      RawImage(image: originalImage!, fit: BoxFit.cover),
                  afterWidget:
                      RawImage(image: lutRenderedImage!, fit: BoxFit.cover),
                  imageWidth: originalImage!.width,
                  imageHeight: originalImage!.height,
                )
              : RawImage(image: lutRenderedImage!, fit: BoxFit.cover),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Icon(Icons.palette_outlined, size: 14,
                  color: colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Text('LUT 预览', style: theme.textTheme.labelSmall),
              const Spacer(),
              TextButton.icon(
                onPressed: onToggleSlider,
                icon: Icon(
                    showSlider ? Icons.image_outlined : Icons.compare_outlined,
                    size: 14),
                label: Text(showSlider ? '单独预览' : '滑动对比',
                    style: const TextStyle(fontSize: 12)),
                style:
                    TextButton.styleFrom(visualDensity: VisualDensity.compact),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
