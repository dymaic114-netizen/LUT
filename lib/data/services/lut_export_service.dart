import 'dart:io';

import 'package:archive/archive.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:path_provider/path_provider.dart';

class LutExportService {
  static Future<String> exportToZip(List<LutItem> items, {String? packName}) async {
    final name = packName ?? 'LUT_Pack_${DateTime.now().millisecondsSinceEpoch}';
    final archive = Archive();

    for (final item in items) {
      final cubeFile = File(item.cubeFilePath);
      if (await cubeFile.exists()) {
        final bytes = await cubeFile.readAsBytes();
        final fileName = item.cubeFilePath.split(Platform.pathSeparator).last;
        archive.addFile(ArchiveFile('$name/LUTs/$fileName', bytes.length, bytes));
      }

      if (item.previewPath != null) {
        final previewFile = File(item.previewPath!);
        if (await previewFile.exists()) {
          final bytes = await previewFile.readAsBytes();
          final fileName = item.previewPath!.split(Platform.pathSeparator).last;
          archive.addFile(ArchiveFile('$name/Previews/$fileName', bytes.length, bytes));
        }
      }
    }

    final readme = StringBuffer()
      ..writeln('$name')
      ..writeln('Exported from 摄影参数搬运工')
      ..writeln('Total LUTs: ${items.length}')
      ..writeln()
      ..writeln('LUTs:');
    for (final item in items) {
      readme.writeln('  - ${item.name} (${item.lutSize}³)${item.author != null ? ' by ${item.author}' : ''}');
    }
    final readmeBytes = readme.toString().codeUnits;
    archive.addFile(ArchiveFile('$name/README.txt', readmeBytes.length, readmeBytes));

    final zipBytes = ZipEncoder().encode(archive);
    if (zipBytes.isEmpty) throw Exception('ZIP encoding failed');

    final tempDir = await getTemporaryDirectory();
    final targetPath = '${tempDir.path}/$name.zip';
    await File(targetPath).writeAsBytes(zipBytes);

    return targetPath;
  }
}
