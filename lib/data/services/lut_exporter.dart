import 'dart:io';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class LutExporter {
  /// 导出单个 .cube 文件
  static Future<void> exportSingleCube(String cubeFilePath, {String? name}) async {
    final file = File(cubeFilePath);
    if (!await file.exists()) return;
    await Share.shareXFiles([XFile(cubeFilePath)], text: name ?? 'LUT');
  }

  /// 批量导出为 ZIP
  static Future<void> exportAsZip(
    List<String> cubeFilePaths, {
    String? packName,
  }) async {
    if (cubeFilePaths.isEmpty) return;

    final archive = Archive();
    final seen = <String>{};

    for (final path in cubeFilePaths) {
      final file = File(path);
      if (!await file.exists()) continue;

      var fileName = path.split(Platform.pathSeparator).last;
      if (seen.contains(fileName)) {
        final ext = fileName.contains('.') ? '.${fileName.split('.').last}' : '';
        final base = fileName.replaceAll(RegExp(r'\.[^.]+$'), '');
        fileName = '${base}_${seen.length}$ext';
      }
      seen.add(fileName);

      final bytes = await file.readAsBytes();
      archive.addFile(ArchiveFile(fileName, bytes.length, bytes));
    }

    if (archive.files.isEmpty) return;

    final name = packName ?? 'LUT_Pack_${DateTime.now().millisecondsSinceEpoch}';
    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes.isEmpty) return;

    final tempDir = await getTemporaryDirectory();
    final zipPath = '${tempDir.path}/$name.zip';
    await File(zipPath).writeAsBytes(zipBytes);

    await Share.shareXFiles([XFile(zipPath)], text: name);

    try {
      await File(zipPath).delete();
    } catch (_) {}
  }

  /// 生成 LUT 渐变缩略图
  /// 取 LUT 中间切片 (G=mid, B=mid) 的 R 横截面 → 渐变条 → 垂直铺满
  static Future<String> generateGradientThumbnail(
    String cubeFilePath, {
    int width = 256,
    int height = 128,
  }) async {
    final file = File(cubeFilePath);
    final lines = await file.readAsLines();

    int size = 32;
    final lutData = <double>[];

    for (var line in lines) {
      line = line.trim();
      if (line.startsWith('LUT_3D_SIZE')) {
        size = int.parse(line.split(RegExp(r'\s+')).last);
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

    final midG = size ~/ 2;
    final midB = size ~/ 2;

    // 构建 RGBA 像素数据
    final pixels = Uint8List(width * height * 4);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final lutR = (x / (width - 1) * (size - 1)).round().clamp(0, size - 1);
        final lutIndex = (midB * size * size + midG * size + lutR) * 3;

        final px = (y * width + x) * 4;
        if (lutIndex + 2 < lutData.length) {
          pixels[px] = (lutData[lutIndex] * 255).round().clamp(0, 255);
          pixels[px + 1] = (lutData[lutIndex + 1] * 255).round().clamp(0, 255);
          pixels[px + 2] = (lutData[lutIndex + 2] * 255).round().clamp(0, 255);
          pixels[px + 3] = 255;
        } else {
          pixels[px] = 0;
          pixels[px + 1] = 0;
          pixels[px + 2] = 0;
          pixels[px + 3] = 255;
        }
      }
    }

    // RGBA → ui.Image
    final descriptor = ui.ImageDescriptor.raw(
      await ui.ImmutableBuffer.fromUint8List(pixels),
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final frame = await codec.getNextFrame();
    final image = frame.image;

    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    if (byteData == null) throw Exception('渐变缩略图编码失败');

    final dir = await getApplicationDocumentsDirectory();
    final thumbsDir = Directory('${dir.path}/lut_thumbnails');
    if (!thumbsDir.existsSync()) await thumbsDir.create(recursive: true);

    final uuid = cubeFilePath
        .split(Platform.pathSeparator)
        .last
        .replaceAll(RegExp(r'\.cube$', caseSensitive: false), '');
    final path = '${thumbsDir.path}/$uuid.png';
    await File(path).writeAsBytes(byteData.buffer.asUint8List());
    return path;
  }
}
