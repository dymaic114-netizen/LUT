import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/application/providers/xiaomi_provider.dart';
import 'package:camera_param_carrier/data/services/lut_parser.dart';
import 'package:camera_param_carrier/data/services/parameter_card_service.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/presentation/widgets/before_after_slider.dart';
import 'package:camera_param_carrier/presentation/widgets/lut_preview_widget.dart';
import 'package:camera_param_carrier/presentation/widgets/param_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class PresetDetailPage extends ConsumerWidget {
  const PresetDetailPage({super.key, required this.uuid});

  final String uuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(presetDetailProvider(uuid));

    return Scaffold(
      appBar: AppBar(title: const Text('预设详情')),
      body: detailAsync.when(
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
              Text('加载失败', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(presetDetailProvider(uuid)),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
        data: (card) {
          if (card == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text('预设不存在',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: () => context.go('/'),
                    child: const Text('返回首页'),
                  ),
                ],
              ),
            );
          }

          return _DetailContent(card: card);
        },
      ),
      bottomNavigationBar: detailAsync.maybeWhen(
        data: (card) => card != null ? _BottomBar(card: card) : null,
        orElse: () => null,
      ),
    );
  }
}

class _DetailContent extends ConsumerStatefulWidget {
  const _DetailContent({required this.card});

  final PresetCard card;

  @override
  ConsumerState<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends ConsumerState<_DetailContent> {
  ui.Image? _sourceImage;
  ui.Image? _lutTexture;
  int? _lutSize;
  bool _loadingLut = false;
  String? _lutError;
  bool _showSlider = true;

  PresetCard get card => widget.card;

  @override
  void initState() {
    super.initState();
    if (card.lutFilePath != null && card.sampleImagePath != null) {
      _loadLutPreview();
    }
  }

  @override
  void didUpdateWidget(covariant _DetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card.lutFilePath != card.lutFilePath ||
        oldWidget.card.sampleImagePath != card.sampleImagePath) {
      _sourceImage?.dispose();
      _lutTexture?.dispose();
      _sourceImage = null;
      _lutTexture = null;
      _lutSize = null;
      _lutError = null;
      if (card.lutFilePath != null && card.sampleImagePath != null) {
        _loadLutPreview();
      }
    }
  }

  @override
  void dispose() {
    _sourceImage?.dispose();
    _lutTexture?.dispose();
    super.dispose();
  }

  Future<void> _loadLutPreview() async {
    setState(() => _loadingLut = true);
    try {
      final sourceBytes = await File(card.sampleImagePath!).readAsBytes();
      final sourceCodec =
          await ui.instantiateImageCodec(sourceBytes, targetWidth: 1080);
      final sourceFrame = await sourceCodec.getNextFrame();
      _sourceImage = sourceFrame.image;

      final result =
          await LutParser.parseCubeFileToTexture(card.lutFilePath!);
      _lutTexture = result.texture;
      _lutSize = result.size;
    } catch (e) {
      _lutError = e.toString();
    } finally {
      if (mounted) setState(() => _loadingLut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasLut = card.lutFilePath != null && card.sampleImagePath != null;
    final paramCount = _countParams();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero image area — LUT preview or sample image
          if (card.sampleImagePath != null)
            hasLut
                ? _LutPreviewSection(
                    loading: _loadingLut,
                    error: _lutError,
                    sourceImage: _sourceImage,
                    lutTexture: _lutTexture,
                    lutSize: _lutSize,
                    showSlider: _showSlider,
                    onToggleSlider: () =>
                        setState(() => _showSlider = !_showSlider),
                  )
                : ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: Image.file(
                      File(card.sampleImagePath!),
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + type
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        card.name,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    _TypeTag(type: card.type),
                  ],
                ),

                // Star rating
                const SizedBox(height: 8),
                _StarRatingRow(
                  rating: card.userRating,
                  onRatingChanged: (rating) {
                    ref.read(presetDetailProvider(card.uuid).notifier)
                        .updateCard(card.copyWith(userRating: rating));
                  },
                ),

                // Collapsible camera params
                if (paramCount > 0)
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(top: 4, bottom: 8),
                    initiallyExpanded: false,
                    dense: true,
                    title: Text(
                      '相机参数 · ${paramCount}项',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    children: [
                      ParamGrid(params: card.parameters),
                    ],
                  ),

                // Collapsible style params
                if (card.styleParams != null)
                  _StyleParamsTile(styleParams: card.styleParams!),

                const SizedBox(height: 8),

                // Notes — compact chips
                _NotesChips(notes: card.notes, deviceModel: card.parameters?.deviceModel),

                // Tags
                if (card.tags.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: card.tags.map((tag) => Chip(
                      label: Text(tag, style: theme.textTheme.labelSmall),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _countParams() {
    final p = card.parameters;
    if (p == null) return 0;
    var count = 0;
    if (p.iso != null) count++;
    if (p.shutterSpeed != null) count++;
    if (p.aperture != null) count++;
    if (p.focalLength != null) count++;
    if (p.whiteBalance != null) count++;
    if (p.exposureComp != null) count++;
    if (p.focusMode != null) count++;
    if (p.deviceModel != null) count++;
    return count;
  }
}

class _LutPreviewSection extends StatelessWidget {
  const _LutPreviewSection({
    required this.loading,
    this.error,
    this.sourceImage,
    this.lutTexture,
    this.lutSize,
    required this.showSlider,
    required this.onToggleSlider,
  });

  final bool loading;
  final String? error;
  final ui.Image? sourceImage;
  final ui.Image? lutTexture;
  final int? lutSize;
  final bool showSlider;
  final VoidCallback onToggleSlider;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
        height: 260,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return SizedBox(
        height: 260,
        child: Center(
          child: Text('LUT 加载失败', style: Theme.of(context).textTheme.bodySmall),
        ),
      );
    }

    if (sourceImage == null || lutTexture == null || lutSize == null) {
      return const SizedBox.shrink();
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
                      RawImage(image: sourceImage!, fit: BoxFit.cover),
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
              Icon(Icons.palette_outlined,
                  size: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Text('LUT 预览',
                  style: Theme.of(context).textTheme.labelSmall),
              const Spacer(),
              TextButton.icon(
                onPressed: onToggleSlider,
                icon: Icon(
                    showSlider ? Icons.image_outlined : Icons.compare_outlined,
                    size: 14),
                label: Text(showSlider ? '单独预览' : '滑动对比',
                    style: const TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StyleParamsTile extends StatelessWidget {
  const _StyleParamsTile({required this.styleParams});

  final dynamic styleParams;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final sp = styleParams;

    final entries = <_StyleEntry>[
      if (sp.tone != null) _StyleEntry('色调', '${sp.tone}'),
      if (sp.colorTemp != null) _StyleEntry('色温偏移', '${sp.colorTemp}'),
      if (sp.colorTone != null) _StyleEntry('色调风格', '${sp.colorTone}'),
      if (sp.vibrance != null) _StyleEntry('自然饱和度', '${sp.vibrance}'),
      if (sp.texture != null) _StyleEntry('纹理', '${sp.texture}'),
    ];

    if (entries.isEmpty) return const SizedBox.shrink();

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(top: 4, bottom: 8),
      initiallyExpanded: false,
      dense: true,
      title: Text(
        '风格参数 · ${entries.length}项',
        style: theme.textTheme.titleSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 3.5,
          padding: EdgeInsets.zero,
          mainAxisSpacing: 4,
          crossAxisSpacing: 8,
          children: entries
              .map((e) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Text(e.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant)),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text(e.value,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: colorScheme.onSurface),
                                overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _StyleEntry {
  const _StyleEntry(this.label, this.value);
  final String label;
  final String value;
}

class _NotesChips extends StatelessWidget {
  const _NotesChips({required this.notes, this.deviceModel});

  final PresetNotes? notes;
  final String? deviceModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final chips = <_NoteChipData>[
      if (notes?.location != null)
        _NoteChipData(Icons.location_on_outlined, notes!.location!),
      if (notes?.weather != null)
        _NoteChipData(Icons.wb_sunny_outlined, notes!.weather!),
      if (notes?.lighting != null)
        _NoteChipData(Icons.light_mode_outlined, notes!.lighting!),
      if (notes?.accessories != null)
        _NoteChipData(Icons.camera_alt_outlined, notes!.accessories!),
      if (deviceModel != null)
        _NoteChipData(Icons.phone_android_outlined, deviceModel!),
    ];

    if (notes?.userNotes != null) {
      chips.add(_NoteChipData(Icons.notes_outlined, notes!.userNotes!));
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: chips
          .map((c) => Chip(
                avatar: Icon(c.icon, size: 14, color: colorScheme.onSurfaceVariant),
                label: Text(c.text,
                    style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant)),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
              ))
          .toList(),
    );
  }
}

class _NoteChipData {
  const _NoteChipData(this.icon, this.text);
  final IconData icon;
  final String text;
}

class _TypeTag extends StatelessWidget {
  const _TypeTag({required this.type});

  final PresetType type;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, color) = switch (type) {
      PresetType.manual => ('Manual', colorScheme.tertiary),
      PresetType.style => ('Style', colorScheme.secondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _BottomBar extends ConsumerWidget {
  const _BottomBar({required this.card});

  final PresetCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exportState = ref.watch(xiaomiExportProvider);
    final isExporting = exportState.isLoading;

    return BottomAppBar(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.copy_outlined),
            tooltip: '复制参数',
            onPressed: () => _copyParams(context),
          ),
          IconButton(
            icon: isExporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_outlined),
            tooltip: '小米分享',
            onPressed: isExporting ? null : () => _shareXiaomi(context, ref),
          ),
          IconButton(
            icon: const Icon(Icons.image_outlined),
            tooltip: '导出长图',
            onPressed: () => context.push('/export/${card.uuid}'),
          ),
          IconButton(
            icon: const Icon(Icons.photo_library_outlined),
            tooltip: '参数卡片',
            onPressed: () => _shareParameterCard(context),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: '编辑',
            onPressed: () => context.push('/preset/${card.uuid}/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: '删除',
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
    );
  }

  void _copyParams(BuildContext context) {
    final p = card.parameters;
    final sp = card.styleParams;
    final n = card.notes;
    final lines = <String>[];

    lines.add('${card.name}');

    final paramParts = <String>[];
    if (p != null) {
      if (p.iso != null) paramParts.add('ISO: ${p.iso}');
      if (p.shutterSpeed != null) paramParts.add('快门: ${p.shutterSpeed}');
      if (p.aperture != null) paramParts.add('光圈: ${p.aperture}');
      if (p.focalLength != null) paramParts.add('焦距: ${p.focalLength}');
      if (p.whiteBalance != null) paramParts.add('白平衡: ${p.whiteBalance}K');
      if (p.exposureComp != null) paramParts.add('曝光补偿: ${p.exposureComp}');
      if (p.focusMode != null) paramParts.add('对焦: ${p.focusMode}');
    }
    if (paramParts.isNotEmpty) lines.add(paramParts.join(' | '));

    final styleParts = <String>[];
    if (sp != null) {
      if (sp.tone != null) styleParts.add('色调: ${sp.tone}');
      if (sp.colorTemp != null) styleParts.add('色温偏移: ${sp.colorTemp}');
      if (sp.colorTone != null) styleParts.add('色调风格: ${sp.colorTone}');
      if (sp.vibrance != null) styleParts.add('自然饱和度: ${sp.vibrance}');
      if (sp.texture != null) styleParts.add('纹理: ${sp.texture}');
    }
    if (styleParts.isNotEmpty) lines.add(styleParts.join(' | '));

    final noteParts = <String>[];
    if (n != null) {
      if (n.location != null) noteParts.add(n.location!);
      if (n.weather != null) noteParts.add(n.weather!);
      if (n.lighting != null) noteParts.add(n.lighting!);
      if (n.accessories != null) noteParts.add(n.accessories!);
    }
    if (p?.deviceModel != null) noteParts.add(p!.deviceModel!);
    if (noteParts.isNotEmpty) lines.add(noteParts.join(' | '));

    Clipboard.setData(ClipboardData(text: lines.join('\n')));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('参数已复制到剪贴板')),
    );
  }

  void _shareXiaomi(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导出小米预设包'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '将当前预设导出为小米相机预设包 ZIP 格式',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: '作者名',
                hintText: '输入你的名字',
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final author = controller.text.trim().isEmpty
                  ? 'user'
                  : controller.text.trim();
              await ref
                  .read(xiaomiExportProvider.notifier)
                  .exportZip(card, author);
            },
            child: const Text('导出'),
          ),
        ],
      ),
    );
  }

  void _shareParameterCard(BuildContext context) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('正在生成参数卡片...'), duration: Duration(seconds: 1)),
      );
      final path = await ParameterCardService.renderCard(card, showWatermark: true);
      await Share.shareXFiles([XFile(path)], text: card.name);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('导出失败: $e')),
        );
      }
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除预设'),
        content: Text('确定要删除"${card.name}"吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref
                  .read(presetDetailProvider(card.uuid).notifier)
                  .deleteCard();
              if (context.mounted) context.go('/');
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}

class _StarRatingRow extends StatelessWidget {
  const _StarRatingRow({
    required this.rating,
    required this.onRatingChanged,
  });

  final int? rating;
  final ValueChanged<int?> onRatingChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (int i = 1; i <= 5; i++)
          GestureDetector(
            onTap: () => onRatingChanged(rating == i ? null : i),
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                rating != null && i <= rating!
                    ? Icons.star
                    : Icons.star_border,
                size: 22,
                color: rating != null && i <= rating!
                    ? Colors.amber
                    : colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
        const SizedBox(width: 8),
        Text(
          rating != null ? '$rating 星' : '点击评分',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
