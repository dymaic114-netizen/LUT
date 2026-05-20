import 'dart:io';

import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:flutter/material.dart';

class PresetCardWidget extends StatelessWidget {
  const PresetCardWidget({
    super.key,
    required this.preset,
    this.onTap,
    this.onLongPress,
    this.isSelected = false,
    this.selectionMode = false,
  });

  final PresetCard preset;
  final ValueChanged<PresetCard>? onTap;
  final ValueChanged<PresetCard>? onLongPress;
  final bool isSelected;
  final bool selectionMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: isSelected ? 0 : 1,
      shape: isSelected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colorScheme.primary, width: 2),
            )
          : null,
      child: InkWell(
        onTap: onTap != null ? () => onTap!(preset) : null,
        onLongPress: onLongPress != null ? () => onLongPress!(preset) : null,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: _buildThumbnail(colorScheme),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          preset.name,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      _TypeTag(type: preset.type),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: _CoreParamsText(params: preset.parameters),
                ),
              ],
            ),
            if (selectionMode)
              Positioned(
                top: 6,
                right: 6,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isSelected
                      ? Icon(Icons.check_circle,
                          color: colorScheme.primary, size: 24)
                      : Icon(Icons.radio_button_unchecked,
                          color: colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                          size: 24),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(ColorScheme colorScheme) {
    if (preset.thumbnailPath != null) {
      final file = File(preset.thumbnailPath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (_, _, _) => _PlaceholderIcon(colorScheme: colorScheme),
        );
      }
    }

    if (preset.sampleImagePath != null) {
      final file = File(preset.sampleImagePath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (_, _, _) => _PlaceholderIcon(colorScheme: colorScheme),
        );
      }
    }

    return _PlaceholderIcon(colorScheme: colorScheme);
  }
}

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.photo_camera_outlined,
        size: 48,
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
      ),
    );
  }
}

class _TypeTag extends StatelessWidget {
  const _TypeTag({required this.type});

  final PresetType type;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, color) = switch (type) {
      PresetType.manual => ('M', colorScheme.tertiary),
      PresetType.style => ('S', colorScheme.secondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _CoreParamsText extends StatelessWidget {
  const _CoreParamsText({required this.params});

  final CameraParams? params;

  @override
  Widget build(BuildContext context) {
    if (params == null) return const SizedBox.shrink();

    final parts = <String>[
      if (params!.iso != null) 'ISO ${params!.iso}',
      if (params!.shutterSpeed != null) params!.shutterSpeed!,
      if (params!.aperture != null) params!.aperture!,
    ];

    if (parts.isEmpty) return const SizedBox.shrink();

    return Text(
      parts.join('  ·  '),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
