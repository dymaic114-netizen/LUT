import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:flutter/material.dart';

class ParamGrid extends StatelessWidget {
  const ParamGrid({super.key, required this.params});

  final CameraParams? params;

  @override
  Widget build(BuildContext context) {
    if (params == null) return const SizedBox.shrink();

    final entries = _buildEntries();
    if (entries.isEmpty) return const SizedBox.shrink();

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 3.5,
      padding: EdgeInsets.zero,
      mainAxisSpacing: 4,
      crossAxisSpacing: 8,
      children: entries.map((e) => _ParamCell(entry: e)).toList(),
    );
  }

  List<_ParamEntry> _buildEntries() {
    final p = params!;
    return [
      if (p.iso != null)
        _ParamEntry(label: 'ISO', value: '${p.iso}'),
      if (p.shutterSpeed != null)
        _ParamEntry(label: '快门', value: p.shutterSpeed!),
      if (p.aperture != null)
        _ParamEntry(label: '光圈', value: 'f/${p.aperture}'),
      if (p.focalLength != null)
        _ParamEntry(label: '焦距', value: '${p.focalLength}mm'),
      if (p.whiteBalance != null)
        _ParamEntry(label: '白平衡', value: '${p.whiteBalance}K'),
      if (p.exposureComp != null)
        _ParamEntry(label: '曝光补偿', value: p.exposureComp!),
      if (p.focusMode != null)
        _ParamEntry(label: '对焦', value: p.focusMode!),
      if (p.deviceModel != null)
        _ParamEntry(label: '设备', value: p.deviceModel!),
    ];
  }
}

class _ParamEntry {
  const _ParamEntry({required this.label, required this.value});

  final String label;
  final String value;
}

class _ParamCell extends StatelessWidget {
  const _ParamCell({required this.entry});

  final _ParamEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Text(
            entry.label,
            style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              entry.value,
              style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurface,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
