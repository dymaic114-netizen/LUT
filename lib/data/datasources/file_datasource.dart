import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

Uint8List _readFileBytes(String path) => File(path).readAsBytesSync();

class FileDataSource {
  Future<String> copyToAppDir(String sourcePath, String uuid) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final samplesDir = Directory('${dir.path}/presets/samples');
      if (!samplesDir.existsSync()) {
        await samplesDir.create(recursive: true);
      }
      final targetPath = '${samplesDir.path}/${uuid}_sample.jpg';
      await File(sourcePath).copy(targetPath);
      return targetPath;
    } catch (e) {
      throw FileOperationFailure('copyToAppDir', sourcePath, e.toString());
    }
  }

  Future<String?> generateThumbnail(String sourcePath, String uuid) async {
    try {
      final bytes = await compute(_readFileBytes, sourcePath);

      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 256,
      );
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw const ExportFailure(ExportStage.decode, '缩略图编码失败');
      }

      final dir = await getApplicationDocumentsDirectory();
      final thumbsDir = Directory('${dir.path}/presets/thumbnails');
      if (!thumbsDir.existsSync()) {
        await thumbsDir.create(recursive: true);
      }
      final targetPath = '${thumbsDir.path}/${uuid}_thumb.png';
      await File(targetPath).writeAsBytes(byteData.buffer.asUint8List());

      return targetPath;
    } on AppFailure {
      rethrow;
    } catch (e) {
      throw FileOperationFailure('generateThumbnail', sourcePath, e.toString());
    }
  }

  Future<void> deleteFile(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw FileOperationFailure('deleteFile', path, e.toString());
    }
  }

  Future<void> cleanupStaleTempFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final now = DateTime.now();
      const staleThreshold = Duration(hours: 24);

      await for (final entity in tempDir.list()) {
        if (entity is File) {
          final stat = await entity.stat();
          if (now.difference(stat.modified) > staleThreshold) {
            await entity.delete();
          }
        }
      }
    } catch (e) {
      throw FileOperationFailure('cleanupStaleTempFiles', '', e.toString());
    }
  }
}
