import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/data/services/lut_parser.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class LutThumbnailGenerator {
  static Future<String> generate({
    required String cubeFilePath,
    required String sampleImagePath,
    required String uuid,
    int targetWidth = 400,
  }) async {
    final sourceBytes = await File(sampleImagePath).readAsBytes();
    final sourceCodec = await ui.instantiateImageCodec(
      sourceBytes,
      targetWidth: targetWidth,
    );
    final sourceFrame = await sourceCodec.getNextFrame();
    final sourceImage = sourceFrame.image;

    final lutResult = await LutParser.parseCubeFileToTexture(cubeFilePath);

    final halfWidth = targetWidth ~/ 2;
    final height = (sourceImage.height * targetWidth / sourceImage.width).round();

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    final lutShader = await _createLutShader(
      sourceImage,
      lutResult.texture,
      lutResult.size,
    );

    // Left half: original
    canvas.drawImageRect(
      sourceImage,
      ui.Rect.fromLTWH(0, 0, sourceImage.width.toDouble() / 2, sourceImage.height.toDouble()),
      ui.Rect.fromLTWH(0, 0, halfWidth.toDouble(), height.toDouble()),
      ui.Paint(),
    );

    // Right half: LUT effect
    canvas.save();
    canvas.clipRect(ui.Rect.fromLTWH(
      halfWidth.toDouble(), 0, halfWidth.toDouble(), height.toDouble(),
    ));
    canvas.translate(halfWidth.toDouble(), 0);
    if (lutShader != null) {
      lutShader.setFloat(0, halfWidth.toDouble());
      lutShader.setFloat(1, height.toDouble());
      canvas.drawRect(
        ui.Rect.fromLTWH(0, 0, halfWidth.toDouble(), height.toDouble()),
        ui.Paint()..shader = lutShader,
      );
    }
    canvas.restore();

    final picture = recorder.endRecording();
    final resultImage = await picture.toImage(targetWidth, height);
    final byteData = await resultImage.toByteData(format: ui.ImageByteFormat.png);

    sourceImage.dispose();
    lutResult.texture.dispose();
    resultImage.dispose();

    if (byteData == null) throw Exception('缩略图编码失败');

    final dir = await getApplicationDocumentsDirectory();
    final previewsDir = Directory('${dir.path}/lut_previews');
    if (!previewsDir.existsSync()) {
      await previewsDir.create(recursive: true);
    }

    final targetPath = '${previewsDir.path}/$uuid.png';
    await File(targetPath).writeAsBytes(byteData.buffer.asUint8List());

    return targetPath;
  }

  static Future<ui.FragmentShader?> _createLutShader(
    ui.Image sourceImage,
    ui.Image lutTexture,
    int lutSize,
  ) async {
    try {
      final program = await ui.FragmentProgram.fromAsset('shaders/lut_preview.frag');
      final shader = program.fragmentShader();
      shader.setFloat(0, sourceImage.width.toDouble());
      shader.setFloat(1, sourceImage.height.toDouble());
      shader.setFloat(2, lutSize.toDouble());
      shader.setImageSampler(0, sourceImage);
      shader.setImageSampler(1, lutTexture);
      return shader;
    } catch (e) {
      debugPrint('LUT shader error: $e');
      return null;
    }
  }
}
