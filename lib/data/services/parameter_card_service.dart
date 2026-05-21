import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:path_provider/path_provider.dart';

class ParameterCardService {
  static const _cardWidth = 1080.0;
  static const _photoAspectRatio = 16 / 9;
  static const _padding = 48.0;
  static const _titleSize = 48.0;
  static const _paramSize = 32.0;
  static const _noteSize = 28.0;
  static const _watermarkSize = 24.0;
  static const _lineSpacing = 12.0;

  static Future<String> renderCard(
    PresetCard card, {
    bool showWatermark = true,
  }) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    var yOffset = 0.0;

    // Background color
    final bgPaint = ui.Paint()..color = const ui.Color(0xFF1A1A2E);
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, _cardWidth, 10000),
      bgPaint,
    );

    // Photo section
    ui.Image? sampleImage;
    if (card.sampleImagePath != null) {
      final file = File(card.sampleImagePath!);
      if (await file.exists()) {
        sampleImage = await _loadImage(file, targetWidth: 1080);
      }
    }

    final photoHeight = sampleImage != null
        ? _cardWidth / _photoAspectRatio
        : 0.0;

    if (sampleImage != null) {
      _drawSamplePhoto(canvas, sampleImage, _cardWidth, photoHeight);
      yOffset += photoHeight;
    }

    // Content section
    yOffset += _padding;
    yOffset = _drawTitle(canvas, card, yOffset);
    yOffset += _lineSpacing * 2;
    yOffset = _drawParams(canvas, card, yOffset);
    yOffset += _lineSpacing;
    yOffset = _drawNotes(canvas, card, yOffset);
    yOffset += _padding;

    // Watermark
    if (showWatermark) {
      yOffset = _drawWatermark(canvas, yOffset);
    }

    // Finalize
    final picture = recorder.endRecording();
    final totalHeight = yOffset.ceil().toDouble();
    final image = await picture.toImage(
      _cardWidth.toInt(),
      totalHeight.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    sampleImage?.dispose();

    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/exports/cards/');
    if (!dir.existsSync()) await dir.create(recursive: true);
    final path = '${appDir.path}/exports/cards/${card.uuid}_card.png';
    await File(path).writeAsBytes(byteData!.buffer.asUint8List());
    return path;
  }

  static void _drawSamplePhoto(
    ui.Canvas canvas,
    ui.Image image,
    double width,
    double height,
  ) {
    final src = _cropCenter(image, width / height);
    canvas.drawImageRect(
      image,
      src,
      ui.Rect.fromLTWH(0, 0, width, height),
      ui.Paint(),
    );
  }

  static ui.Rect _cropCenter(ui.Image image, double targetRatio) {
    final imgRatio = image.width / image.height;
    if (imgRatio > targetRatio) {
      final cropWidth = image.height * targetRatio;
      final offsetX = (image.width - cropWidth) / 2;
      return ui.Rect.fromLTWH(offsetX, 0, cropWidth, image.height.toDouble());
    } else {
      final cropHeight = image.width / targetRatio;
      final offsetY = (image.height - cropHeight) / 2;
      return ui.Rect.fromLTWH(0, offsetY, image.width.toDouble(), cropHeight);
    }
  }

  static double _drawTitle(ui.Canvas canvas, PresetCard card, double y) {
    final nameBuilder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontSize: _titleSize,
      fontWeight: ui.FontWeight.bold,
      textAlign: ui.TextAlign.left,
    ))
      ..pushStyle(ui.TextStyle(color: const ui.Color(0xFFFFFFFF)))
      ..addText(card.name);

    final nameParagraph = nameBuilder.build()
      ..layout(ui.ParagraphConstraints(width: _cardWidth - _padding * 2 - 120));

    canvas.drawParagraph(nameParagraph, ui.Offset(_padding, y));

    // Type tag
    final typeLabel = card.type == PresetType.manual ? 'Manual' : 'Style';
    final typeColor = card.type == PresetType.manual
        ? const ui.Color(0xFF7C4DFF)
        : const ui.Color(0xFF00BCD4);

    final tagBuilder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontSize: _paramSize - 4,
      fontWeight: ui.FontWeight.w600,
    ))
      ..pushStyle(ui.TextStyle(color: typeColor))
      ..addText(typeLabel);
    final tagParagraph = tagBuilder.build()
      ..layout(const ui.ParagraphConstraints(width: 120));

    final tagX = _cardWidth - _padding - tagParagraph.maxIntrinsicWidth - 16;
    final tagY = y + (_titleSize - tagParagraph.height) / 2;

    final tagBgPaint = ui.Paint()..color = typeColor.withValues(alpha: 0.15);
    final tagBgRect = ui.RRect.fromRectAndRadius(
      ui.Rect.fromLTWH(
        tagX - 8,
        tagY - 4,
        tagParagraph.maxIntrinsicWidth + 16,
        tagParagraph.height + 8,
      ),
      const ui.Radius.circular(6),
    );
    canvas.drawRRect(tagBgRect, tagBgPaint);
    canvas.drawParagraph(tagParagraph, ui.Offset(tagX, tagY));

    return y + nameParagraph.height;
  }

  static double _drawParams(ui.Canvas canvas, PresetCard card, double y) {
    final p = card.parameters;
    final sp = card.styleParams;
    if (p == null && sp == null) return y;

    final lines = <String>[];

    // Camera params line 1: ISO · Shutter · Aperture
    final line1Parts = <String>[];
    if (p?.iso != null) line1Parts.add('ISO ${p!.iso}');
    if (p?.shutterSpeed != null) line1Parts.add(p!.shutterSpeed!);
    if (p?.aperture != null) line1Parts.add(p!.aperture!);
    if (line1Parts.isNotEmpty) lines.add(line1Parts.join('  ·  '));

    // Camera params line 2: Focal · WB · EV · Focus
    final line2Parts = <String>[];
    if (p?.focalLength != null) line2Parts.add('焦距 ${p!.focalLength}');
    if (p?.whiteBalance != null) line2Parts.add('白平衡 ${p!.whiteBalance}K');
    if (p?.exposureComp != null) line2Parts.add('EV ${p!.exposureComp}');
    if (p?.focusMode != null) line2Parts.add(p!.focusMode!);
    if (line2Parts.isNotEmpty) lines.add(line2Parts.join('  ·  '));

    // Style params
    final styleParts = <String>[];
    if (sp?.tone != null) styleParts.add('色调 ${sp!.tone}');
    if (sp?.colorTemp != null) styleParts.add('色温 ${sp!.colorTemp}');
    if (sp?.colorTone != null) styleParts.add('色调风格 ${sp!.colorTone}');
    if (sp?.vibrance != null) styleParts.add('饱和度 ${sp!.vibrance}');
    if (sp?.texture != null) styleParts.add('纹理 ${sp!.texture}');
    if (styleParts.isNotEmpty) lines.add(styleParts.join('  ·  '));

    var currentY = y;
    for (final line in lines) {
      final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
        fontSize: _paramSize,
        fontWeight: ui.FontWeight.w400,
      ))
        ..pushStyle(ui.TextStyle(color: const ui.Color(0xFFE0E0E0)))
        ..addText(line);

      final paragraph = builder.build()
        ..layout(ui.ParagraphConstraints(
          width: _cardWidth - _padding * 2,
        ));

      canvas.drawParagraph(paragraph, ui.Offset(_padding, currentY));
      currentY += paragraph.height + _lineSpacing;
    }

    return currentY;
  }

  static double _drawNotes(ui.Canvas canvas, PresetCard card, double y) {
    final n = card.notes;
    final parts = <String>[];
    if (n?.location != null) parts.add('📍 ${n!.location}');
    if (n?.weather != null) parts.add(n!.weather!);
    if (n?.lighting != null) parts.add(n!.lighting!);
    if (n?.accessories != null) parts.add(n!.accessories!);
    if (card.parameters?.deviceModel != null) {
      parts.add('📱 ${card.parameters!.deviceModel}');
    }
    if (parts.isEmpty) return y;

    final text = parts.join('  ·  ');
    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontSize: _noteSize,
    ))
      ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF9E9E9E)))
      ..addText(text);

    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(
        width: _cardWidth - _padding * 2,
      ));

    canvas.drawParagraph(paragraph, ui.Offset(_padding, y));
    return y + paragraph.height;
  }

  static double _drawWatermark(ui.Canvas canvas, double y) {
    const dividerY = 8.0;
    final dividerPaint = ui.Paint()
      ..color = const ui.Color(0xFF424242)
      ..strokeWidth = 1;
    canvas.drawLine(
      ui.Offset(_padding, y),
      ui.Offset(_cardWidth - _padding, y),
      dividerPaint,
    );
    y += dividerY + 12;

    final builder = ui.ParagraphBuilder(ui.ParagraphStyle(
      fontSize: _watermarkSize,
      textAlign: ui.TextAlign.center,
    ))
      ..pushStyle(ui.TextStyle(color: const ui.Color(0xFF616161)))
      ..addText('摄影参数搬运工');

    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: _cardWidth - _padding * 2));

    canvas.drawParagraph(paragraph, ui.Offset(_padding, y));
    return y + paragraph.height + 8;
  }

  static Future<ui.Image> _loadImage(File file, {int targetWidth = 1080}) async {
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: targetWidth);
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
