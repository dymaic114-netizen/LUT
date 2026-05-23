import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/data/services/lut_parser.dart';

/// Renders a LUT effect onto a source image and returns the resulting ui.Image.
class LutRenderer {
  /// Render source image with LUT applied at [targetWidth] pixels.
  /// If targetWidth is null, uses source image's native resolution.
  static Future<ui.Image> render({
    required String cubeFilePath,
    required String sourceImagePath,
    int? targetWidth,
  }) async {
    // Load source image
    final sourceBytes = await File(sourceImagePath).readAsBytes();
    final sourceCodec = await ui.instantiateImageCodec(
      sourceBytes,
      targetWidth: targetWidth,
    );
    final sourceFrame = await sourceCodec.getNextFrame();
    final sourceImage = sourceFrame.image;

    // Parse LUT to texture
    final lutResult = await LutParser.parseCubeFileToTexture(cubeFilePath);

    // Render LUT effect via shader on PictureRecorder (pixel coordinates, no DPR ambiguity)
    final renderedImage = await _renderWithShader(sourceImage, lutResult.texture, lutResult.size);

    sourceImage.dispose();
    lutResult.texture.dispose();

    return renderedImage;
  }

  /// Render using an already-loaded ui.Image and LUT texture.
  static Future<ui.Image> renderFromImages({
    required ui.Image sourceImage,
    required ui.Image lutTexture,
    required int lutSize,
  }) async {
    return _renderWithShader(sourceImage, lutTexture, lutSize);
  }

  static Future<ui.Image> _renderWithShader(
    ui.Image sourceImage,
    ui.Image lutTexture,
    int lutSize,
  ) async {
    final program = await ui.FragmentProgram.fromAsset('shaders/lut_preview.frag');
    final shader = program.fragmentShader();

    // PictureRecorder canvas uses pixel coordinates directly — no DPR scaling needed
    shader.setFloat(0, sourceImage.width.toDouble());
    shader.setFloat(1, sourceImage.height.toDouble());
    shader.setFloat(2, lutSize.toDouble());
    shader.setImageSampler(0, sourceImage);
    shader.setImageSampler(1, lutTexture);

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, sourceImage.width.toDouble(), sourceImage.height.toDouble()),
      ui.Paint()..shader = shader,
    );
    final picture = recorder.endRecording();

    final image = await picture.toImage(sourceImage.width, sourceImage.height);
    return image;
  }
}
