import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';
import 'package:flutter/material.dart';

enum ExportTemplate {
  pureWhite,
  darkMode,
  filmBorder,
}

extension ExportTemplateX on ExportTemplate {
  String get label => switch (this) {
        ExportTemplate.pureWhite => '纯白',
        ExportTemplate.darkMode => '暗黑',
        ExportTemplate.filmBorder => '胶片',
      };

  String get icon => switch (this) {
        ExportTemplate.pureWhite => '☐',
        ExportTemplate.darkMode => '◼',
        ExportTemplate.filmBorder => '▨',
      };
}

class ExportCanvasPainter {
  static const int exportWidth = 1080;
  static const int maxExportHeight = 4096;

  Future<ui.Image> render({
    required PresetCard card,
    required ui.Image? sampleImage,
    required ExportTemplate template,
  }) async {
    final contentHeight = _calculateHeight(card, sampleImage);
    final height = math.min(contentHeight, maxExportHeight);

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    switch (template) {
      case ExportTemplate.pureWhite:
        _drawPureWhite(canvas, card, sampleImage, Size(exportWidth.toDouble(), height.toDouble()));
      case ExportTemplate.darkMode:
        _drawDarkMode(canvas, card, sampleImage, Size(exportWidth.toDouble(), height.toDouble()));
      case ExportTemplate.filmBorder:
        _drawFilmBorder(canvas, card, sampleImage, Size(exportWidth.toDouble(), height.toDouble()));
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(exportWidth, height);
    picture.dispose();
    return image;
  }

  int _calculateHeight(PresetCard card, ui.Image? sampleImage) {
    var height = 80;
    if (sampleImage != null) {
      final imgHeight = (sampleImage.height / sampleImage.width * exportWidth).round();
      height += imgHeight + 40;
    }
    height += 80;
    height += _paramRowCount(card.parameters) * 64 + 40;
    if (card.styleParams != null) {
      final styleCount = _styleParamRowCount(card.styleParams!);
      height += styleCount > 0 ? (styleCount / 2).ceil() * 64 + 40 : 0;
    }
    if (card.notes != null) height += _notesHeight(card.notes!);
    if (card.tags.isNotEmpty) height += 80;
    height += 120;
    return height;
  }

  int _paramRowCount(CameraParams? p) {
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

  int _styleParamRowCount(StyleParams sp) {
    var count = 0;
    if (sp.tone != null) count++;
    if (sp.colorTemp != null) count++;
    if (sp.colorTone != null) count++;
    if (sp.vibrance != null) count++;
    if (sp.texture != null) count++;
    return count;
  }

  int _notesHeight(PresetNotes notes) {
    var h = 40;
    if (notes.location != null) h += 32;
    if (notes.weather != null) h += 32;
    if (notes.lighting != null) h += 32;
    if (notes.accessories != null) h += 32;
    if (notes.userNotes != null) h += 48;
    return h;
  }

  // ── Pure White ──

  void _drawPureWhite(ui.Canvas canvas, PresetCard card, ui.Image? sampleImage, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), ui.Paint()..color = const Color(0xFFFFFFFF));

    var y = 60.0;
    if (sampleImage != null) {
      y = _drawSampleImage(canvas, sampleImage, 0, y, size.width);
      y += 32;
    }

    y = _drawTitle(canvas, card.name, 48, y, size.width, const Color(0xFF1A1A1A));
    y += 12;
    y = _drawTypeTag(canvas, card.type, 48, y, const Color(0xFF6750A4));
    y += 24;
    y = _drawSectionTitle(canvas, '摄影参数', 48, y, const Color(0xFF1A1A1A));
    y += 8;
    y = _drawParams(canvas, card.parameters, 48, y, size.width - 96,
        labelColor: const Color(0xFF666666), valueColor: const Color(0xFF1A1A1A));
    y += 16;

    if (card.styleParams != null) {
      y = _drawSectionTitle(canvas, '风格参数', 48, y, const Color(0xFF1A1A1A));
      y += 8;
      y = _drawStyleParams(canvas, card.styleParams!, 48, y, size.width - 96,
          labelColor: const Color(0xFF666666), valueColor: const Color(0xFF1A1A1A));
      y += 16;
    }

    if (card.notes != null) {
      y = _drawNotes(canvas, card.notes!, 48, y, size.width - 96,
          labelColor: const Color(0xFF999999), valueColor: const Color(0xFF444444));
    }

    if (card.tags.isNotEmpty) {
      y += 16;
      y = _drawTags(canvas, card.tags, 48, y,
          bgColor: const Color(0xFFF0F0F0), textColor: const Color(0xFF666666));
    }

    _drawFooter(canvas, y + 40, size, color: const Color(0xFFBBBBBB));
  }

  // ── Dark Mode ──

  void _drawDarkMode(ui.Canvas canvas, PresetCard card, ui.Image? sampleImage, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), ui.Paint()..color = const Color(0xFF1A1A2E));

    var y = 60.0;
    if (sampleImage != null) {
      y = _drawSampleImage(canvas, sampleImage, 0, y, size.width);
      y += 32;
    }

    y = _drawTitle(canvas, card.name, 48, y, size.width, const Color(0xFFE8E8E8));
    y += 12;
    y = _drawTypeTag(canvas, card.type, 48, y, const Color(0xFFBB86FC));
    y += 24;
    y = _drawSectionTitle(canvas, '摄影参数', 48, y, const Color(0xFFE8E8E8));
    y += 8;
    y = _drawParams(canvas, card.parameters, 48, y, size.width - 96,
        labelColor: const Color(0xFF888899), valueColor: const Color(0xFFE0E0E0));
    y += 16;

    if (card.styleParams != null) {
      y = _drawSectionTitle(canvas, '风格参数', 48, y, const Color(0xFFE8E8E8));
      y += 8;
      y = _drawStyleParams(canvas, card.styleParams!, 48, y, size.width - 96,
          labelColor: const Color(0xFF888899), valueColor: const Color(0xFFE0E0E0));
      y += 16;
    }

    if (card.notes != null) {
      y = _drawNotes(canvas, card.notes!, 48, y, size.width - 96,
          labelColor: const Color(0xFF666677), valueColor: const Color(0xFFBBBBCC));
    }

    if (card.tags.isNotEmpty) {
      y += 16;
      y = _drawTags(canvas, card.tags, 48, y,
          bgColor: const Color(0xFF2A2A3E), textColor: const Color(0xFFAAAACC));
    }

    _drawFooter(canvas, y + 40, size, color: const Color(0xFF555566));
  }

  // ── Film Border ──

  void _drawFilmBorder(ui.Canvas canvas, PresetCard card, ui.Image? sampleImage, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), ui.Paint()..color = const Color(0xFF0A0A0A));

    const borderW = 48.0;
    final contentW = size.width - borderW * 2;

    for (var x = borderW + 40; x < size.width - borderW; x += 72) {
      _drawSprocketHole(canvas, x, 20, 20, 12);
    }

    var y = 56.0;
    _drawText(canvas, '01A', Offset(borderW, y - 4), 14, const Color(0xFFFF6600), italic: true);

    if (sampleImage != null) {
      y = _drawSampleImage(canvas, sampleImage, borderW, y, contentW, maxRatio: 0.5);
      y += 16;
    }

    for (var x = borderW + 40; x < size.width - borderW; x += 72) {
      _drawSprocketHole(canvas, x, y, 20, 12);
    }
    y += 28;

    _drawText(canvas, 'KODAK PORTRA 400', Offset(borderW, y), 12, const Color(0xFFFFAA00));
    y += 24;

    y = _drawTitle(canvas, card.name, borderW, y, contentW, const Color(0xFFE8E0D0));
    y += 12;
    y = _drawSectionTitle(canvas, '摄影参数', borderW, y, const Color(0xFFE8E0D0));
    y += 8;
    y = _drawParams(canvas, card.parameters, borderW, y, contentW - 24,
        labelColor: const Color(0xFFAA9988), valueColor: const Color(0xFFE0D8C8));
    y += 16;

    if (card.styleParams != null) {
      y = _drawSectionTitle(canvas, '风格参数', borderW, y, const Color(0xFFE8E0D0));
      y += 8;
      y = _drawStyleParams(canvas, card.styleParams!, borderW, y, contentW - 24,
          labelColor: const Color(0xFFAA9988), valueColor: const Color(0xFFE0D8C8));
      y += 16;
    }

    if (card.notes != null) {
      y = _drawNotes(canvas, card.notes!, borderW, y, contentW - 24,
          labelColor: const Color(0xFF887766), valueColor: const Color(0xFFCCBBAA));
    }

    if (card.tags.isNotEmpty) {
      y += 16;
      y = _drawTags(canvas, card.tags, borderW, y,
          bgColor: const Color(0xFF1A1A1A), textColor: const Color(0xFFCCBBAA));
    }

    y += 24;
    for (var x = borderW + 40; x < size.width - borderW; x += 72) {
      _drawSprocketHole(canvas, x, y, 20, 12);
    }
    y += 28;

    _drawText(canvas, '∎ 36', Offset(borderW, y), 12, const Color(0xFFFF6600), italic: true);
  }

  // ── Shared helpers ──

  double _drawSampleImage(ui.Canvas canvas, ui.Image image, double x, double y, double width,
      {double maxRatio = 0.6}) {
    final imgAspect = image.width / image.height;
    var imgHeight = width / imgAspect;
    final maxHeight = maxExportHeight * maxRatio;
    if (imgHeight > maxHeight) imgHeight = maxHeight;

    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    final dst = Rect.fromLTWH(x, y, width, imgHeight);
    canvas.drawImageRect(image, src, dst, ui.Paint());

    return y + imgHeight;
  }

  double _drawTitle(ui.Canvas canvas, String text, double x, double y, double maxWidth, Color color) {
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontSize: 44,
      fontWeight: ui.FontWeight.bold,
      maxLines: 2,
      ellipsis: '...',
    ))
      ..pushStyle(ui.TextStyle(color: color))
      ..addText(text);

    final paragraph = builder.build()..layout(ui.ParagraphConstraints(width: maxWidth - x * 2));
    canvas.drawParagraph(paragraph, Offset(x, y));
    return y + paragraph.height;
  }

  double _drawTypeTag(ui.Canvas canvas, PresetType type, double x, double y, Color color) {
    final label = type.name.toUpperCase();
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 14, fontWeight: ui.FontWeight.w600))
      ..pushStyle(ui.TextStyle(color: color))
      ..addText(label);
    final p = builder.build()..layout(const ui.ParagraphConstraints(width: 200));
    canvas.drawParagraph(p, Offset(x, y));
    return y + 20;
  }

  double _drawSectionTitle(ui.Canvas canvas, String text, double x, double y, Color color) {
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 24, fontWeight: ui.FontWeight.w600))
      ..pushStyle(ui.TextStyle(color: color))
      ..addText(text);
    final p = builder.build()..layout(const ui.ParagraphConstraints(width: 800));
    canvas.drawParagraph(p, Offset(x, y));
    return y + p.height;
  }

  double _drawParams(ui.Canvas canvas, CameraParams? params, double x, double y, double width,
      {required Color labelColor, required Color valueColor}) {
    if (params == null) return y;

    final entries = <_KV>[
      if (params.iso != null) _KV('ISO', '${params.iso}'),
      if (params.shutterSpeed != null) _KV('快门', params.shutterSpeed!),
      if (params.aperture != null) _KV('光圈', params.aperture!),
      if (params.focalLength != null) _KV('焦距', '${params.focalLength}mm'),
      if (params.whiteBalance != null) _KV('白平衡', '${params.whiteBalance}K'),
      if (params.exposureComp != null) _KV('曝光补偿', params.exposureComp!),
      if (params.focusMode != null) _KV('对焦', params.focusMode!),
      if (params.deviceModel != null) _KV('设备', params.deviceModel!),
    ];

    return _drawKeyValueList(canvas, entries, x, y, width, labelColor: labelColor, valueColor: valueColor);
  }

  double _drawStyleParams(ui.Canvas canvas, StyleParams sp, double x, double y, double width,
      {required Color labelColor, required Color valueColor}) {
    final entries = <_KV>[
      if (sp.tone != null) _KV('色调', '${sp.tone}'),
      if (sp.colorTemp != null) _KV('色温偏移', '${sp.colorTemp}'),
      if (sp.colorTone != null) _KV('色调风格', '${sp.colorTone}'),
      if (sp.vibrance != null) _KV('自然饱和度', '${sp.vibrance}'),
      if (sp.texture != null) _KV('纹理', '${sp.texture}'),
    ];

    if (entries.isEmpty) return y;
    return _drawKeyValueList(canvas, entries, x, y, width, labelColor: labelColor, valueColor: valueColor);
  }

  double _drawKeyValueList(ui.Canvas canvas, List<_KV> entries, double x, double y, double width,
      {required Color labelColor, required Color valueColor}) {
    final colWidth = width / 2;
    for (var i = 0; i < entries.length; i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final cx = x + col * colWidth;
      final cy = y + row * 64.0;

      _drawText(canvas, entries[i].label, Offset(cx, cy), 20, labelColor);
      _drawText(canvas, entries[i].value, Offset(cx, cy + 26), 28, valueColor, weight: ui.FontWeight.w500);
    }

    final rows = (entries.length / 2).ceil();
    return y + rows * 64.0;
  }

  double _drawNotes(ui.Canvas canvas, PresetNotes notes, double x, double y, double width,
      {required Color labelColor, required Color valueColor}) {
    _drawText(canvas, '备注', Offset(x, y), 16, labelColor, weight: ui.FontWeight.w600);
    var cy = y + 28;

    final items = <_KV>[
      if (notes.location != null) _KV('地点', notes.location!),
      if (notes.weather != null) _KV('天气', notes.weather!),
      if (notes.lighting != null) _KV('光线', notes.lighting!),
      if (notes.accessories != null) _KV('附件', notes.accessories!),
    ];

    for (final item in items) {
      _drawText(canvas, '${item.label}: ${item.value}', Offset(x, cy), 14, valueColor);
      cy += 32;
    }

    if (notes.userNotes != null) {
      final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 14, maxLines: 3))
        ..pushStyle(ui.TextStyle(color: valueColor))
        ..addText(notes.userNotes!);
      final p = builder.build()..layout(ui.ParagraphConstraints(width: width));
      canvas.drawParagraph(p, Offset(x, cy));
      cy += p.height;
    }

    return cy;
  }

  double _drawTags(ui.Canvas canvas, List<String> tags, double x, double y,
      {required Color bgColor, required Color textColor}) {
    var cx = x;
    for (final tag in tags) {
      final text = '#$tag';
      final builder = ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 14))
        ..pushStyle(ui.TextStyle(color: textColor))
        ..addText(text);
      final p = builder.build()..layout(const ui.ParagraphConstraints(width: 300));

      final pw = p.maxIntrinsicWidth + 20;
      final ph = p.height + 12;

      final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(cx, y, pw, ph), const Radius.circular(4));
      canvas.drawRRect(rrect, ui.Paint()..color = bgColor);
      canvas.drawParagraph(p, Offset(cx + 10, y + 6));

      cx += pw + 8;
      if (cx > exportWidth - 100) {
        cx = x;
        y += ph + 6;
      }
    }
    return y + 36;
  }

  void _drawFooter(ui.Canvas canvas, double y, Size size, {Color color = const Color(0xFFBBBBBB)}) {
    _drawText(canvas, '摄影参数搬运工', Offset(48, y), 12, color);
    final dateStr = DateTime.now().toString().substring(0, 10);
    _drawText(canvas, dateStr, Offset(size.width - 160, y), 12, color);
  }

  void _drawSprocketHole(ui.Canvas canvas, double x, double y, double w, double h) {
    final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(3));
    canvas.drawRRect(rrect, ui.Paint()..color = const Color(0xFF222222));
    canvas.drawRRect(rrect, ui.Paint()
      ..color = const Color(0xFF0A0A0A)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 1);
  }

  void _drawText(ui.Canvas canvas, String text, Offset offset, double fontSize, Color color,
      {ui.FontWeight? weight, bool italic = false}) {
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontSize: fontSize,
      fontWeight: weight ?? ui.FontWeight.normal,
      fontStyle: italic ? ui.FontStyle.italic : ui.FontStyle.normal,
    ))
      ..pushStyle(ui.TextStyle(color: color))
      ..addText(text);

    final p = builder.build()..layout(const ui.ParagraphConstraints(width: 1000));
    canvas.drawParagraph(p, offset);
  }
}

class _KV {
  const _KV(this.label, this.value);
  final String label;
  final String value;
}
