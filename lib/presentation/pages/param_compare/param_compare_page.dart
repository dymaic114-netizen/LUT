import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:flutter/material.dart';

class ParamComparePage extends StatelessWidget {
  const ParamComparePage({super.key, required this.presets});

  final List<PresetCard> presets;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('参数对比 (${presets.length})')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo comparison
            _PhotoComparison(presets: presets),
            const SizedBox(height: 16),

            // Parameter table
            _ParamTable(presets: presets),
          ],
        ),
      ),
    );
  }
}

class _PhotoComparison extends StatelessWidget {
  const _PhotoComparison({required this.presets});

  final List<PresetCard> presets;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: presets.map((preset) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: preset.sampleImagePath != null
                        ? Image.asset(
                            preset.sampleImagePath!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHigh,
                              child: const Icon(Icons.photo_camera_outlined),
                            ),
                          )
                        : Container(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHigh,
                            child: const Icon(Icons.photo_camera_outlined),
                          ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  preset.name,
                  style: Theme.of(context).textTheme.labelSmall,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ParamTable extends StatelessWidget {
  const _ParamTable({required this.presets});

  final List<PresetCard> presets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final rows = <_ParamRow>[
      _ParamRow('ISO', presets.map((p) => p.parameters?.iso?.toString()).toList()),
      _ParamRow('快门', presets.map((p) => p.parameters?.shutterSpeed).toList()),
      _ParamRow('光圈', presets.map((p) => p.parameters?.aperture).toList()),
      _ParamRow('焦距', presets.map((p) => p.parameters?.focalLength).toList()),
      _ParamRow('白平衡', presets.map((p) => p.parameters?.whiteBalance != null ? '${p.parameters!.whiteBalance}K' : null).toList()),
      _ParamRow('曝光补偿', presets.map((p) => p.parameters?.exposureComp).toList()),
      _ParamRow('对焦', presets.map((p) => p.parameters?.focusMode).toList()),
      _ParamRow('色调', presets.map((p) => p.styleParams?.tone?.toString()).toList()),
      _ParamRow('色温偏移', presets.map((p) => p.styleParams?.colorTemp?.toString()).toList()),
      _ParamRow('自然饱和度', presets.map((p) => p.styleParams?.vibrance?.toString()).toList()),
    ];

    // Filter to only show rows with at least one value
    final visibleRows = rows.where((r) => r.values.any((v) => v != null)).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Table(
          columnWidths: {
            0: const FixedColumnWidth(72),
            for (int i = 0; i < presets.length; i++)
              i + 1: const FlexColumnWidth(),
          },
          children: [
            // Header row
            TableRow(
              children: [
                _tableCell('', style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                )),
                ...presets.map((p) => _tableCell(
                  p.type == PresetType.manual ? 'Manual' : 'Style',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: p.type == PresetType.manual
                        ? colorScheme.tertiary
                        : colorScheme.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                  align: TextAlign.center,
                )),
              ],
            ),
            // Data rows
            ...visibleRows.map((row) => _buildDataRow(row, theme, colorScheme)),
          ],
        ),
      ),
    );
  }

  TableRow _buildDataRow(_ParamRow row, ThemeData theme, ColorScheme colorScheme) {
    final hasDifference = _hasDiff(row.values);

    return TableRow(
      children: [
        _tableCell(
          row.label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        ...row.values.map((v) {
          final displayValue = v ?? '-';
          return _tableCell(
            displayValue,
            style: theme.textTheme.bodySmall?.copyWith(
              color: hasDifference && v != null
                  ? colorScheme.primary
                  : colorScheme.onSurface,
              fontWeight: hasDifference && v != null
                  ? FontWeight.w600
                  : FontWeight.normal,
            ),
            align: TextAlign.center,
          );
        }),
      ],
    );
  }

  bool _hasDiff(List<String?> values) {
    if (values.length < 2) return false;
    final first = values.first;
    return values.any((v) => v != first);
  }

  Widget _tableCell(String text, {TextStyle? style, TextAlign align = TextAlign.left}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Text(
        text,
        style: style,
        textAlign: align,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _ParamRow {
  const _ParamRow(this.label, this.values);

  final String label;
  final List<String?> values;
}
