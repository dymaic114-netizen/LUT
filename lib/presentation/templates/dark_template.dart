import 'dart:io';

import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/presentation/templates/template_base.dart';
import 'package:camera_param_carrier/presentation/widgets/param_grid.dart';
import 'package:flutter/material.dart';

const _textColor = Color(0xFFF0F0F0);
const _labelColor = Color(0xFF999999);
const _dividerColor = Color(0xFF333333);
const _cellBgColor = Color(0xFF1E1E1E);
const _bgTop = Color(0xFF0D0D0D);
const _bgBottom = Color(0xFF1A1A1A);

Widget buildDarkTemplate(
  BuildContext context,
  TemplateData data, {
  required double width,
}) {
  final s = width / 390.0;
  final card = data.card;
  final samplePath = data.sampleImagePath ?? card.sampleImagePath;

  return Container(
    width: width,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_bgTop, _bgBottom],
      ),
    ),
    padding: EdgeInsets.all(16 * s),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SampleSection(path: samplePath, width: width, s: s),
        SizedBox(height: 16 * s),
        Text(
          card.name,
          style: TextStyle(
            fontSize: 20 * s,
            fontWeight: FontWeight.bold,
            color: _textColor,
          ),
        ),
        SizedBox(height: 12 * s),
        Theme(
          data: ThemeData(
            colorScheme: const ColorScheme.dark(
              surfaceContainerLow: _cellBgColor,
              onSurface: _textColor,
              onSurfaceVariant: _labelColor,
            ),
            textTheme: Typography.whiteCupertino.copyWith(
              labelSmall: TextStyle(fontSize: 11 * s, color: _labelColor),
              bodySmall: TextStyle(fontSize: 12 * s, color: _textColor),
            ),
          ),
          child: ParamGrid(params: card.parameters),
        ),
        _GlowDivider(s: s),
        if (_hasNotes(card.notes)) ...[
          _NotesList(notes: card.notes!, s: s),
          SizedBox(height: 12 * s),
        ],
        _BrandFooter(createdAt: card.createdAt, s: s),
      ],
    ),
  );
}

bool _hasNotes(PresetNotes? notes) {
  if (notes == null) return false;
  return notes.location != null ||
      notes.weather != null ||
      notes.lighting != null ||
      notes.accessories != null ||
      notes.userNotes != null;
}

class _SampleSection extends StatelessWidget {
  const _SampleSection({
    required this.path,
    required this.width,
    required this.s,
  });

  final String? path;
  final double width;
  final double s;

  @override
  Widget build(BuildContext context) {
    final imageHeight = width * 0.67;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12 * s),
      child: SizedBox(
        height: imageHeight,
        child: path != null && File(path!).existsSync()
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(path!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _Placeholder(s: s),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 80 * s,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0),
                            Colors.black.withValues(alpha: 0.5),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : _Placeholder(s: s),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.s});

  final double s;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF222222),
      child: Center(
        child: Icon(
          Icons.photo_camera_outlined,
          size: 48 * s,
          color: const Color(0xFF555555),
        ),
      ),
    );
  }
}

class _GlowDivider extends StatelessWidget {
  const _GlowDivider({required this.s});

  final double s;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24 * s,
      alignment: Alignment.center,
      child: Container(
        height: 1,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _dividerColor.withValues(alpha: 0),
              _dividerColor,
              _dividerColor.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList({required this.notes, required this.s});

  final PresetNotes notes;
  final double s;

  @override
  Widget build(BuildContext context) {
    final entries = _buildEntries();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: entries
          .map((e) => Padding(
                padding: EdgeInsets.only(bottom: 6 * s),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(e.icon, size: 16 * s, color: _labelColor),
                    SizedBox(width: 6 * s),
                    Text(
                      e.label,
                      style: TextStyle(fontSize: 12 * s, color: _labelColor),
                    ),
                    SizedBox(width: 4 * s),
                    Expanded(
                      child: Text(
                        e.value,
                        style: TextStyle(fontSize: 12 * s, color: _textColor),
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }

  List<_NoteEntry> _buildEntries() {
    return [
      if (notes.location != null)
        _NoteEntry(
          icon: Icons.location_on_outlined,
          label: '地点',
          value: notes.location!,
        ),
      if (notes.weather != null)
        _NoteEntry(
          icon: Icons.wb_sunny_outlined,
          label: '天气',
          value: notes.weather!,
        ),
      if (notes.lighting != null)
        _NoteEntry(
          icon: Icons.light_mode_outlined,
          label: '光线',
          value: notes.lighting!,
        ),
      if (notes.accessories != null)
        _NoteEntry(
          icon: Icons.camera_alt_outlined,
          label: '附件',
          value: notes.accessories!,
        ),
      if (notes.userNotes != null)
        _NoteEntry(
          icon: Icons.notes_outlined,
          label: '备注',
          value: notes.userNotes!,
        ),
    ];
  }
}

class _NoteEntry {
  const _NoteEntry({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _BrandFooter extends StatelessWidget {
  const _BrandFooter({required this.createdAt, required this.s});

  final DateTime createdAt;
  final double s;

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${createdAt.year}.${createdAt.month.toString().padLeft(2, '0')}.${createdAt.day.toString().padLeft(2, '0')}';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '摄影参数搬运工',
          style: TextStyle(fontSize: 11 * s, color: _labelColor),
        ),
        Text(
          dateStr,
          style: TextStyle(fontSize: 11 * s, color: _labelColor),
        ),
      ],
    );
  }
}
