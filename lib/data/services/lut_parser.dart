import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

class LutMetadata {
  const LutMetadata({
    required this.size,
    this.name,
    this.author,
    this.description,
  });

  final String? name;
  final String? author;
  final String? description;
  final int size;
}

class LutParseResult {
  const LutParseResult({
    required this.pixels,
    required this.textureSize,
    required this.size,
  });

  final Uint8List pixels;
  final int textureSize;
  final int size;
}

class LutParser {
  static Future<LutMetadata> parseMetadata(String cubeFilePath) async {
    final file = File(cubeFilePath);
    final lines = await file.readAsLines();

    String? name;
    String? author;
    String? description;
    int size = 32;

    for (final line in lines.take(50)) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      if (trimmed.startsWith('TITLE')) {
        final match = RegExp(r'TITLE\s+"([^"]+)"').firstMatch(trimmed);
        if (match != null) name = match.group(1);
      } else if (trimmed.startsWith('LUT_3D_SIZE')) {
        size = int.parse(trimmed.split(RegExp(r'\s+')).last);
      } else if (trimmed.startsWith('#')) {
        final comment = trimmed.substring(1).trim();
        final authorMatch = RegExp(r'Author:\s*(.+)', caseSensitive: false)
            .firstMatch(comment);
        if (authorMatch != null) {
          author = authorMatch.group(1)?.trim();
          continue;
        }
        final descMatch = RegExp(r'Description:\s*(.+)', caseSensitive: false)
            .firstMatch(comment);
        if (descMatch != null) {
          description = descMatch.group(1)?.trim();
        }
      }
    }

    return LutMetadata(
      size: size,
      name: name,
      author: author,
      description: description,
    );
  }

  static Future<({ui.Image texture, int size})> parseCubeFileToTexture(
    String cubeFilePath,
  ) async {
    final file = File(cubeFilePath);
    final lines = await file.readAsLines();

    final result = await Isolate.run(() => _parseCubeData(lines));

    final descriptor = ui.ImageDescriptor.raw(
      await ui.ImmutableBuffer.fromUint8List(result.pixels),
      width: result.textureSize,
      height: result.textureSize,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final frame = await codec.getNextFrame();
    return (texture: frame.image, size: result.size);
  }

  static LutParseResult _parseCubeData(List<String> lines) {
    int size = 32;
    final lutData = <double>[];

    for (var line in lines) {
      line = line.trim();
      if (line.startsWith('LUT_3D_SIZE')) {
        size = int.parse(line.split(' ').last);
      } else if (line.startsWith('#') ||
          line.isEmpty ||
          line.startsWith('TITLE') ||
          line.startsWith('DOMAIN_')) {
        continue;
      } else {
        final values = line.split(' ').map((s) => double.parse(s)).toList();
        lutData.addAll(values);
      }
    }

    final gridSize = math.sqrt(size.toDouble()).ceil();
    if (size < 2) {
      throw ArgumentError('LUT size must be >= 2. Got: $size.');
    }
    final expectedEntries = size * size * size * 3;
    if (lutData.length < expectedEntries) {
      throw ArgumentError(
        'LUT data incomplete: expected $expectedEntries values for size $size, '
        'got ${lutData.length}.',
      );
    }
    final textureSize = gridSize * size;
    final pixels = Uint8List(textureSize * textureSize * 4);

    for (int b = 0; b < size; b++) {
      final gridCol = b % gridSize;
      final gridRow = b ~/ gridSize;
      final offsetX = gridCol * size;
      final offsetY = gridRow * size;

      for (int g = 0; g < size; g++) {
        for (int r = 0; r < size; r++) {
          final lutIndex = (b * size * size + g * size + r) * 3;
          final px = offsetX + r;
          final py = offsetY + g;
          final pixelIndex = (py * textureSize + px) * 4;

          pixels[pixelIndex] =
              (lutData[lutIndex] * 255).round().clamp(0, 255);
          pixels[pixelIndex + 1] =
              (lutData[lutIndex + 1] * 255).round().clamp(0, 255);
          pixels[pixelIndex + 2] =
              (lutData[lutIndex + 2] * 255).round().clamp(0, 255);
          pixels[pixelIndex + 3] = 255;
        }
      }
    }

    return LutParseResult(
      pixels: pixels,
      textureSize: textureSize,
      size: size,
    );
  }
}
