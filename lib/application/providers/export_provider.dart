import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:camera_param_carrier/core/utils/pixel_ratio_calculator.dart';
import 'package:camera_param_carrier/platform/memory_bridge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_gallery_saver2_fixed/image_gallery_saver2_fixed.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'export_provider.g.dart';

@riverpod
class LongImageExport extends _$LongImageExport {
  @override
  AsyncValue<String?> build() => const AsyncData(null);

  Future<void> exportLongImage({
    required GlobalKey boundaryKey,
    required double contentHeight,
  }) async {
    state = const AsyncLoading();
    try {
      await WidgetsBinding.instance.endOfFrame;

      final boundary = boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null || !boundary.hasSize) {
        throw const ExportFailure(
            ExportStage.render, 'Widget not yet rendered');
      }

      final memoryMB = await MemoryBridge.getAvailableMemoryMB();
      if (memoryMB < 100) {
        throw const ExportFailure(
            ExportStage.render, 'Insufficient memory');
      }

      final ratio = calculatePixelRatio(contentHeight);
      final image = await boundary.toImage(pixelRatio: ratio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null) {
        throw const ExportFailure(ExportStage.save, 'Failed to encode image');
      }

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${tempDir.path}/exports/export_$timestamp.png';
      await Directory('${tempDir.path}/exports/').create(recursive: true);
      await File(filePath).writeAsBytes(byteData.buffer.asUint8List());

      await ImageGallerySaver.saveFile(filePath);

      state = AsyncData(filePath);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
    }
  }
}
