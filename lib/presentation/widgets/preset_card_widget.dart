import 'dart:io';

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
    final colorScheme = Theme.of(context).colorScheme;

    final hasImage = _hasImage();

    return GestureDetector(
      onTap: onTap != null ? () => onTap!(preset) : null,
      onLongPress: onLongPress != null ? () => onLongPress!(preset) : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 2)
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image or placeholder
            hasImage ? _buildImage() : _buildPlaceholder(colorScheme),

            // Bottom gradient overlay with text
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomOverlay(),
            ),

            // Type dot — top right
            if (hasImage)
              Positioned(
                top: 8,
                right: 8,
                child: _TypeDot(type: preset.type),
              ),

            // Selection indicator
            if (selectionMode)
              Positioned(
                top: 6,
                left: 6,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: isSelected
                      ? Icon(Icons.check_circle,
                          color: colorScheme.primary, size: 24)
                      : Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.radio_button_unchecked,
                              color: Colors.white.withValues(alpha: 0.7),
                              size: 24),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  bool _hasImage() {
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

  Widget _buildImage() {
    final path = preset.thumbnailPath ?? preset.sampleImagePath;
    if (path == null) return const SizedBox.shrink();

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }

  Widget _buildPlaceholder(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHigh,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_camera_outlined,
            size: 36,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          Text(
            preset.name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBottomOverlay() {
    final params = preset.parameters;
    final paramParts = <String>[
      if (params?.iso != null) 'ISO ${params!.iso}',
      if (params?.shutterSpeed != null) params!.shutterSpeed!,
      if (params?.aperture != null) params!.aperture!,
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 24, 10, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.6),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            preset.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (paramParts.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              paramParts.join(' · '),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 10,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _TypeDot extends StatelessWidget {
  const _TypeDot({required this.type});

  final PresetType type;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = switch (type) {
      PresetType.manual => colorScheme.tertiary,
      PresetType.style => colorScheme.secondary,
    };

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 4,
          ),
        ],
      ),
    );
  }
}
