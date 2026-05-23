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
import 'package:google_fonts/google_fonts.dart';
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
        setState(() { _loading = false; _error = '无预览图'; });
        return;
      }

      final sourceBytes = await File(previewPath).readAsBytes();
      final codec = await ui.instantiateImageCodec(sourceBytes);
      final frame = await codec.getNextFrame();
      _originalImage = frame.image;

      final lutResult = await LutParser.parseCubeFileToTexture(item.cubeFilePath);

      _lutRenderedImage = await LutRenderer.renderFromImages(
        sourceImage: _originalImage!,
        lutTexture: lutResult.texture,
        lutSize: lutResult.size,
      );

      lutResult.texture.dispose();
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
      debugPrint('Rendered thumbnail save failed: $e');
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
      try { await File(exportPath).delete(); } catch (_) {}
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
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text('删除', style: Theme.of(ctx).textTheme.titleLarge),
        content: Text('${item.name} 将被永久删除。',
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

    await ref.read(lutDetailProvider(widget.uuid).notifier).deleteItem();
    if (mounted) context.go('/');
  }

  Future<void> _showEditDialog(LutItem item) async {
    final nameController = TextEditingController(text: item.name);
    final scenariosController =
        TextEditingController(text: item.suitableScenarios ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text('编辑', style: Theme.of(ctx).textTheme.titleLarge),
        content: SizedBox(
          width: MediaQuery.of(ctx).size.width * 0.85,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LUT 名称',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8E8E93),
                    letterSpacing: 0.3,
                  )),
              const SizedBox(height: 6),
              TextField(
                controller: nameController,
                autofocus: true,
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  color: const Color(0xFFFAFAF5),
                ),
                decoration: const InputDecoration(hintText: '名称'),
              ),
              const SizedBox(height: 20),
              Text('适合使用场景',
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF8E8E93),
                    letterSpacing: 0.3,
                  )),
              const SizedBox(height: 6),
              TextField(
                controller: scenariosController,
                maxLines: 3,
                style: GoogleFonts.dmSans(
                  fontSize: 16,
                  color: const Color(0xFFFAFAF5),
                ),
                decoration: const InputDecoration(
                  hintText: '例：室内/日光环境，偏自然、清爽风格',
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
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF6B00)),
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

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: const Text('预览'),
        actions: [
          detailAsync.maybeWhen(
            data: (item) => item != null
                ? PopupMenuButton<String>(
                    color: const Color(0xFF242424),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case 'edit': _showEditDialog(item);
                        case 'change_preview': _changePreviewImage(item);
                        case 'export_cube': _exportCube(item);
                        case 'export_rendered': _exportRenderedImage(item);
                        case 'delete': _deleteLut(item);
                      }
                    },
                    itemBuilder: (ctx) => [
                      _menuItem('edit', Icons.edit_outlined, '编辑信息'),
                      _menuItem('change_preview', Icons.image_outlined, '更换预览图'),
                      _menuItem('export_cube', Icons.share_outlined, '导出 .cube'),
                      _menuItem('export_rendered', Icons.photo_camera_outlined, '导出渲染图'),
                      _menuItem('delete', Icons.delete_outline, '删除',
                          color: const Color(0xFFFF453A)),
                    ],
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: detailAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6B00), strokeWidth: 2),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 40, color: Color(0xFFFF453A)),
              const SizedBox(height: 16),
              Text('加载失败', style: GoogleFonts.dmSans(
                fontSize: 16, color: const Color(0xFFFAFAF5))),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => ref.invalidate(lutDetailProvider(widget.uuid)),
                child: const Text('重试', style: TextStyle(color: Color(0xFFFF6B00))),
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
                  Text('LUT 不存在', style: GoogleFonts.dmSans(
                    fontSize: 16, color: const Color(0xFFFAFAF5))),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: const Text('返回', style: TextStyle(color: Color(0xFFFF6B00))),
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

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label,
      {Color? color}) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color ?? const Color(0xFFAEAEB2)),
          const SizedBox(width: 12),
          Text(label, style: GoogleFonts.dmSans(
            fontSize: 14, color: color ?? const Color(0xFFFAFAF5))),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, LutItem item) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Preview area — edge-to-edge
          if (item.previewPath != null && File(item.previewPath!).existsSync())
            _PreviewSection(
              loading: _loading,
              error: _error,
              originalImage: _originalImage,
              lutRenderedImage: _lutRenderedImage,
              showSlider: _showSlider,
              onToggleSlider: () => setState(() => _showSlider = !_showSlider),
              onRetry: () => _loadPreview(item),
            )
          else
            GestureDetector(
              onTap: () => _changePreviewImage(item),
              child: Container(
                height: 280,
                color: const Color(0xFF1A1A1A),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined,
                          size: 40,
                          color: const Color(0xFF8E8E93).withValues(alpha: 0.3)),
                      const SizedBox(height: 12),
                      Text('添加预览图',
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF8E8E93),
                          )),
                    ],
                  ),
                ),
              ),
            ),

          // Info section — spacious, minimal
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.name,
                          style: GoogleFonts.dmSans(
                            fontSize: 26,
                            fontWeight: FontWeight.w300,
                            letterSpacing: -0.5,
                            color: const Color(0xFFFAFAF5),
                          )),
                    ),
                    GestureDetector(
                      onTap: () => ref
                          .read(lutDetailProvider(widget.uuid).notifier)
                          .toggleFavorite(),
                      child: Icon(
                        item.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 28,
                        color: item.isFavorite
                            ? const Color(0xFFFF6B00)
                            : const Color(0xFF8E8E93),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Specs strip
                Row(
                  children: [
                    _SpecChip(label: item.category),
                    const SizedBox(width: 8),
                    _SpecChip(label: '${item.lutSize}³'),
                    if (item.author != null) ...[
                      const SizedBox(width: 8),
                      _SpecChip(label: item.author!),
                    ],
                  ],
                ),
                if (item.suitableScenarios != null &&
                    item.suitableScenarios!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('适合使用场景',
                      style: GoogleFonts.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: const Color(0xFF8E8E93),
                      )),
                  const SizedBox(height: 6),
                  Text(item.suitableScenarios!,
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 1.6,
                        color: const Color(0xFFAEAEB2),
                      )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Spec chip — minimal dot separator style

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF242424),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFAEAEB2),
          )),
    );
  }
}

// ── Preview section

class _PreviewSection extends StatelessWidget {
  const _PreviewSection({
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
    if (loading) {
      return const SizedBox(
        height: 280,
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFFF6B00), strokeWidth: 2),
        ),
      );
    }

    if (error != null || originalImage == null || lutRenderedImage == null) {
      return SizedBox(
        height: 280,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('LUT 加载失败',
                  style: GoogleFonts.dmSans(fontSize: 13, color: const Color(0xFF8E8E93))),
              const SizedBox(height: 12),
              TextButton(
                onPressed: onRetry,
                child: const Text('重试', style: TextStyle(color: Color(0xFFFF6B00))),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        showSlider
            ? BeforeAfterSlider(
                beforeWidget: RawImage(image: originalImage!, fit: BoxFit.cover),
                afterWidget: RawImage(image: lutRenderedImage!, fit: BoxFit.cover),
                imageWidth: originalImage!.width,
                imageHeight: originalImage!.height,
              )
            : RawImage(image: lutRenderedImage!, fit: BoxFit.cover),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF6B00),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text('LUT 预览',
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: const Color(0xFF8E8E93),
                  )),
              const Spacer(),
              GestureDetector(
                onTap: onToggleSlider,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF242424),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        showSlider ? Icons.image_outlined : Icons.compare_outlined,
                        size: 14,
                        color: const Color(0xFFAEAEB2),
                      ),
                      const SizedBox(width: 4),
                      Text(showSlider ? '单独预览' : '滑动对比',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFAEAEB2),
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
