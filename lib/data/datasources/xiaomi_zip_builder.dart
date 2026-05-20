import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:camera_param_carrier/domain/models/xiaomi_preset.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';
import 'package:path_provider/path_provider.dart';

class XiaomiZipBuilder {
  Future<File> generateManualPresetZip({
    required PresetCard card,
    required String author,
    bool sorted = false,
  }) async {
    final archive = Archive();

    archive.addFile(ArchiveFile('t', 0, Uint8List(0)));
    archive.addFile(ArchiveFile('ac', 0, Uint8List(0)));
    archive.addFile(ArchiveFile('v_3', 0, Uint8List(0)));

    if (card.parameters != null) {
      final paramEntries = XiaomiParamsMapper.toXiaomiParams(card.parameters!);
      for (final entry in paramEntries.entries) {
        final fileName = '${entry.key}_${entry.value}';
        archive.addFile(ArchiveFile(fileName, 0, Uint8List(0)));
      }
    }

    if (card.styleParams != null) {
      _addStyleParams(archive, card.styleParams!);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sortedPrefix = sorted ? '!_' : '';
    final zipFileName =
        '${sortedPrefix}Manual_${author}_${timestamp}_${card.name}.zip';

    return _writeZip(archive, zipFileName);
  }

  Future<File> generateStylePresetZip({
    required PresetCard card,
    required String author,
    bool sorted = false,
  }) async {
    final archive = Archive();

    archive.addFile(ArchiveFile('t', 0, Uint8List(0)));
    archive.addFile(ArchiveFile('ac', 0, Uint8List(0)));
    archive.addFile(ArchiveFile('v_2', 0, Uint8List(0)));

    if (card.parameters != null) {
      final paramEntries = XiaomiParamsMapper.toXiaomiParams(card.parameters!);
      for (final entry in paramEntries.entries) {
        final fileName = '${entry.key}_${entry.value}';
        archive.addFile(ArchiveFile(fileName, 0, Uint8List(0)));
      }
    }

    if (card.styleParams != null) {
      _addStyleParams(archive, card.styleParams!);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final sortedPrefix = sorted ? '!_' : '';
    final zipFileName =
        '${sortedPrefix}Style_${author}_${timestamp}_${card.name}.zip';

    return _writeZip(archive, zipFileName);
  }

  Future<XiaomiPresetData> parseZip(File zipFile) async {
    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    var zipFileName = zipFile.uri.pathSegments.last;

    // Strip sorted prefix !__
    if (zipFileName.startsWith('!_')) {
      zipFileName = zipFileName.substring(2);
    }

    final builder = XiaomiPresetDataBuilder();
    builder.applyZipFileName(zipFileName);

    for (final file in archive) {
      final name = file.name;
      // Handle entries that may be inside a directory
      final baseName = name.contains('/')
          ? name.substring(name.lastIndexOf('/') + 1)
          : name;
      if (baseName.startsWith('p_pref_')) {
        builder.applyEntry(baseName);
      }
    }

    // v_2/v_3 only as fallback when filename parsing fails
    if (builder.type == null) {
      for (final file in archive) {
        if (file.name == 'v_2') {
          builder.type = XiaomiPresetType.style;
        } else if (file.name == 'v_3') {
          builder.type = XiaomiPresetType.manual;
        }
      }
    }

    final data = builder.build();
    if (data == null) {
      throw ExportFailure(
        ExportStage.decode,
        '无法解析小米预设 ZIP: ${zipFile.path}',
      );
    }
    return data;
  }

  void _addStyleParams(Archive archive, StyleParams params) {
    if (params.tone != null) {
      archive.addFile(ArchiveFile(
        XiaomiPrefKey.tone.toFileName('${params.tone}'),
        0,
        Uint8List(0),
      ));
    }
    if (params.colorTemp != null) {
      archive.addFile(ArchiveFile(
        XiaomiPrefKey.colorTemp.toFileName('${params.colorTemp}'),
        0,
        Uint8List(0),
      ));
    }
    if (params.colorTone != null) {
      archive.addFile(ArchiveFile(
        XiaomiPrefKey.colorTone.toFileName('${params.colorTone}'),
        0,
        Uint8List(0),
      ));
    }
    if (params.vibrance != null) {
      archive.addFile(ArchiveFile(
        XiaomiPrefKey.vibrance.toFileName('${params.vibrance}'),
        0,
        Uint8List(0),
      ));
    }
    if (params.texture != null) {
      archive.addFile(ArchiveFile(
        XiaomiPrefKey.texture.toFileName('${params.texture}'),
        0,
        Uint8List(0),
      ));
    }
  }

  Future<File> _writeZip(Archive archive, String zipFileName) async {
    final zipEncoder = ZipEncoder();
    final zipBytes = zipEncoder.encode(archive);
    if (zipBytes.isEmpty) {
      throw const ExportFailure(ExportStage.zip, 'ZIP 编码失败');
    }

    final tempDir = await getTemporaryDirectory();
    final exportDir = Directory('${tempDir.path}/exports/zips');
    if (!exportDir.existsSync()) {
      await exportDir.create(recursive: true);
    }

    final file = File('${exportDir.path}/$zipFileName');
    await file.writeAsBytes(zipBytes);
    return file;
  }
}
