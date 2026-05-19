import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:camera_param_carrier/core/utils/crashlytics_helper.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/presentation/widgets/export_template.dart';
import 'package:path_provider/path_provider.dart';

class ImageExportService {
  Future<File> exportLongImage({
    required PresetCard card,
    required ExportTemplate template,
  }) async {
    ui.Image? sampleImage;
    try {
      if (card.sampleImagePath != null) {
        final file = File(card.sampleImagePath!);
        if (await file.exists()) {
          sampleImage = await _loadSampleImage(file);
        }
      }

      final painter = ExportCanvasPainter();
      final image = await painter.render(
        card: card,
        sampleImage: sampleImage,
        template: template,
      );

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();

      if (byteData == null || byteData.lengthInBytes == 0) {
        throw const ExportFailure(ExportStage.render, '图片渲染失败');
      }

      final tempDir = await getTemporaryDirectory();
      final exportDir = Directory('${tempDir.path}/exports/images');
      if (!exportDir.existsSync()) {
        await exportDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${card.name}_${template.name}_$timestamp.png';
      final file = File('${exportDir.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      return file;
    } catch (e, stack) {
      CrashlyticsHelper.recordError(e, stack, reason: 'exportLongImage');
      if (e is AppFailure) rethrow;
      throw ExportFailure(ExportStage.render, e.toString());
    } finally {
      sampleImage?.dispose();
    }
  }

  Future<ui.Image> _loadSampleImage(File file) async {
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1080);
    final frame = await codec.getNextFrame();
    return frame.image;
  }
}
