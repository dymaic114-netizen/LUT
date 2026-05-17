import 'package:camera_param_carrier/application/providers/export_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/presentation/templates/template_base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

class ExportPage extends ConsumerStatefulWidget {
  const ExportPage({super.key, required this.uuid});

  final String uuid;

  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  TemplateStyle _selectedStyle = TemplateStyle.pureWhite;
  final _boundaryKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(presetDetailProvider(widget.uuid));
    final exportState = ref.watch(longImageExportProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('导出长图')),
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
                onPressed: () =>
                    ref.invalidate(presetDetailProvider(widget.uuid)),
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
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant
                        .withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text('预设不存在',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            );
          }

          return Column(
            children: [
              _StyleSelector(
                selected: _selectedStyle,
                onChanged: (style) => setState(() => _selectedStyle = style),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: RepaintBoundary(
                    key: _boundaryKey,
                    child: buildTemplate(
                      context,
                      TemplateData(
                        card: card,
                        style: _selectedStyle,
                      ),
                    ),
                  ),
                ),
              ),
              _ExportBar(
                exportState: exportState,
                onExport: () => _handleExport(card),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _handleExport(PresetCard card) async {
    final boundaryContext = _boundaryKey.currentContext;
    if (boundaryContext == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('页面未渲染完成，请稍后重试')),
      );
      return;
    }

    final renderObject = boundaryContext.findRenderObject();
    if (renderObject == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('模板未渲染完成，请稍后重试')),
      );
      return;
    }

    final renderBox = renderObject as RenderBox;
    if (!renderBox.hasSize) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('模板未渲染完成，请稍后重试')),
      );
      return;
    }

    await ref.read(longImageExportProvider.notifier).exportLongImage(
          boundaryKey: _boundaryKey,
          contentHeight: renderBox.size.height,
        );

    final result = ref.read(longImageExportProvider);
    if (!mounted) return;

    result.when(
      data: (filePath) {
        if (filePath != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('已保存到相册'),
              action: SnackBarAction(
                label: '分享',
                onPressed: () => Share.shareXFiles(
                  [XFile(filePath)],
                  subject: card.name,
                ),
              ),
            ),
          );
        }
      },
      error: (error, _) {
        final message = error is AppFailure
            ? error.userMessage
            : '导出失败，请重试';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      },
      loading: () {},
    );
  }
}

class _StyleSelector extends StatelessWidget {
  const _StyleSelector({
    required this.selected,
    required this.onChanged,
  });

  final TemplateStyle selected;
  final ValueChanged<TemplateStyle> onChanged;

  static const _styles = [
    (TemplateStyle.pureWhite, '纯白', Icons.light_mode_outlined),
    (TemplateStyle.dark, '暗黑', Icons.dark_mode_outlined),
    (TemplateStyle.retro, '复古', Icons.camera_alt_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _styles.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (style, label, icon) = _styles[index];
          final isSelected = style == selected;

          return ChoiceChip(
            avatar: Icon(icon, size: 18),
            label: Text(label),
            selected: isSelected,
            onSelected: (_) => onChanged(style),
            selectedColor: colorScheme.primaryContainer,
          );
        },
      ),
    );
  }
}

class _ExportBar extends StatelessWidget {
  const _ExportBar({
    required this.exportState,
    required this.onExport,
  });

  final AsyncValue<String?> exportState;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: exportState.isLoading
            ? const SizedBox(
                height: 48,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Text('正在导出...'),
                    ],
                  ),
                ),
              )
            : SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  onPressed: onExport,
                  icon: const Icon(Icons.save_alt),
                  label: const Text('导出到相册'),
                ),
              ),
      ),
    );
  }
}
