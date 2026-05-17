import 'dart:io';

import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/presentation/templates/template_base.dart';
import 'package:camera_param_carrier/presentation/widgets/param_grid.dart';
import 'package:flutter/material.dart';

const _textColor = Color(0xFF4A3728);
const _labelColor = Color(0xFF8B7355);
const _dividerColor = Color(0xFFC4B49A);
const _cellBgColor = Color(0xFFEDE6D8);
const _bgColor = Color(0xFFF5F0E8);
const _filmBorderColor = Color(0xFF2C2C2C);
const _filmPerfColor = Color(0xFFD4CFC5);

Widget buildRetroTemplate(
  BuildContext context,
  TemplateData data, {
  required double width,
}) {
  final s = width / 390.0;
  final card = data.card;
  final samplePath = data.sampleImagePath ?? card.sampleImagePath;

  return Container(
    width: width,
    color: _bgColor,
    padding: EdgeInsets.all(16 * s),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FilmSampleSection(path: samplePath, width: width, s: s),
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
            colorScheme: const ColorScheme.light(
              surfaceContainerLow: _cellBgColor,
              onSurface: _textColor,
              onSurfaceVariant: _labelColor,
            ),
            textTheme: Typography.blackCupertino.copyWith(
              labelSmall: TextStyle(fontSize: 11 * s, color: _labelColor),
              bodySmall: TextStyle(fontSize: 12 * s, color: _textColor),
            ),
          ),
          child: ParamGrid(params: card.parameters),
        ),
        _HandwrittenDivider(s: s),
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

class _FilmSampleSection extends StatelessWidget {
  const _FilmSampleSection({
    required this.path,
    required this.width,
    required this.s,
  });

  final String? path;
  final double width;
  final double s;

  @override
  Widget build(BuildContext context) {
    final borderWidth = 8 * s;
    final perfPadding = 4 * s;
    final imageHeight = width * 0.67;
    final totalHeight = imageHeight + borderWidth * 2;

    return Container(
      height: totalHeight,
      decoration: BoxDecoration(
        color: _filmBorderColor,
        borderRadius: BorderRadius.circular(4 * s),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: perfPadding,
              vertical: borderWidth + 4 * s,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: _buildPerforations(totalHeight),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: borderWidth,
                bottom: borderWidth,
                right: borderWidth,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2 * s),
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
                            height: 60 * s,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0),
                                    Colors.black.withValues(alpha: 0.2),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : _Placeholder(s: s),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPerforations(double totalHeight) {
    final perfSize = 5 * s;
    final spacing = 16 * s;
    final count = (totalHeight / spacing).floor();
    return List.generate(count, (_) {
      return Padding(
        padding: EdgeInsets.only(bottom: 6 * s),
        child: Container(
          width: perfSize,
          height: perfSize,
          decoration: BoxDecoration(
            color: _filmPerfColor,
            borderRadius: BorderRadius.circular(1.5 * s),
          ),
        ),
      );
    });
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.s});

  final double s;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8E0D0),
      child: Center(
        child: Icon(
          Icons.photo_camera_outlined,
          size: 48 * s,
          color: const Color(0xFFB8A88A),
        ),
      ),
    );
  }
}

class _HandwrittenDivider extends StatelessWidget {
  const _HandwrittenDivider({required this.s});

  final double s;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, 24 * s),
      painter: _WavyLinePainter(
        color: _dividerColor,
        strokeWidth: 1.2 * s,
      ),
    );
  }
}

class _WavyLinePainter extends CustomPainter {
  const _WavyLinePainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final cy = size.height / 2;
    final path = Path();
    path.moveTo(0, cy);

    double x = 0;
    while (x < size.width) {
      final waveWidth = 12.0 + (x * 7 % 5);
      final amplitude = 1.5 + (x * 3 % 2);
      path.quadraticBezierTo(
        x + waveWidth * 0.5,
        cy + amplitude,
        x + waveWidth,
        cy,
      );
      x += waveWidth;
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavyLinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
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
