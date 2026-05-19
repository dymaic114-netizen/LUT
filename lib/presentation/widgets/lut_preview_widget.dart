import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class LutPreviewWidget extends StatefulWidget {
  const LutPreviewWidget({
    super.key,
    required this.sourceImage,
    required this.lutTexture,
    required this.lutSize,
    this.fit = BoxFit.cover,
  });

  final ui.Image sourceImage;
  final ui.Image lutTexture;
  final int lutSize;
  final BoxFit fit;

  @override
  State<LutPreviewWidget> createState() => _LutPreviewWidgetState();
}

class _LutPreviewWidgetState extends State<LutPreviewWidget> {
  ui.FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    _loadShader();
  }

  @override
  void didUpdateWidget(covariant LutPreviewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lutSize != widget.lutSize ||
        oldWidget.sourceImage != widget.sourceImage ||
        oldWidget.lutTexture != widget.lutTexture) {
      _updateShaderUniforms();
    }
  }

  Future<void> _loadShader() async {
    final program = await ui.FragmentProgram.fromAsset(
      'shaders/lut_preview.frag',
    );
    if (!mounted) return;
    setState(() {
      _shader = program.fragmentShader();
    });
    _updateShaderUniforms();
  }

  void _updateShaderUniforms() {
    final shader = _shader;
    if (shader == null) return;

    shader.setFloat(0, widget.sourceImage.width.toDouble());
    shader.setFloat(1, widget.sourceImage.height.toDouble());
    shader.setFloat(2, widget.lutSize.toDouble());
    shader.setImageSampler(0, widget.sourceImage);
    shader.setImageSampler(1, widget.lutTexture);
  }

  @override
  Widget build(BuildContext context) {
    if (_shader == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return CustomPaint(
      painter: _LutPreviewPainter(
        shader: _shader!,
        sourceWidth: widget.sourceImage.width,
        sourceHeight: widget.sourceImage.height,
        fit: widget.fit,
      ),
    );
  }
}

class _LutPreviewPainter extends CustomPainter {
  _LutPreviewPainter({
    required this.shader,
    required this.sourceWidth,
    required this.sourceHeight,
    required this.fit,
  });

  final ui.FragmentShader shader;
  final int sourceWidth;
  final int sourceHeight;
  final BoxFit fit;

  @override
  void paint(Canvas canvas, Size size) {
    final srcSize = Size(sourceWidth.toDouble(), sourceHeight.toDouble());
    final fittedSize = _applyBoxFit(fit, srcSize, size);

    shader.setFloat(0, fittedSize.width);
    shader.setFloat(1, fittedSize.height);

    final offset = Offset(
      (size.width - fittedSize.width) / 2,
      (size.height - fittedSize.height) / 2,
    );

    canvas.translate(offset.dx, offset.dy);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, fittedSize.width, fittedSize.height),
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(covariant _LutPreviewPainter oldDelegate) {
    return oldDelegate.shader != shader ||
        oldDelegate.sourceWidth != sourceWidth ||
        oldDelegate.sourceHeight != sourceHeight;
  }

  Size _applyBoxFit(BoxFit fit, Size source, Size destination) {
    switch (fit) {
      case BoxFit.cover:
        final scale = math.max(
          destination.width / source.width,
          destination.height / source.height,
        );
        return source * scale;
      case BoxFit.contain:
        final scale = math.min(
          destination.width / source.width,
          destination.height / source.height,
        );
        return source * scale;
      case BoxFit.fill:
        return destination;
      default:
        final scale = math.max(
          destination.width / source.width,
          destination.height / source.height,
        );
        return source * scale;
    }
  }
}
