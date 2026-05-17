import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:camera_param_carrier/data/datasources/isar_datasource.dart';
import 'package:camera_param_carrier/data/models/preset_card_isar.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:path_provider/path_provider.dart';

class BackupService {
  BackupService(this._isarDs);

  final IsarDataSource _isarDs;

  Future<File> exportLightweight(List<PresetCardIsar> cards) async {
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '${dir.path}/backups/presets_backup_$timestamp.json';

    await Directory('${dir.path}/backups/').create(recursive: true);

    final jsonList = cards.map((c) => c.toMap()).toList();
    final jsonStr = const JsonEncoder.withIndent('  ').convert(jsonList);

    final file = File(filePath);
    await file.writeAsString(jsonStr);
    return file;
  }

  Future<File> exportFull(List<PresetCardIsar> cards) async {
    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final zipPath = '${dir.path}/backups/presets_full_$timestamp.zip';

    await Directory('${dir.path}/backups/').create(recursive: true);

    final archive = Archive();

    final jsonList = cards.map((c) => c.toMap()).toList();
    final jsonStr = const JsonEncoder.withIndent('  ').convert(jsonList);
    final jsonBytes = utf8.encode(jsonStr);
    archive.addFile(ArchiveFile('presets.json', jsonBytes.length, jsonBytes));

    for (final card in cards) {
      if (card.sampleImagePath != null) {
        final sampleFile = File(card.sampleImagePath!);
        if (sampleFile.existsSync()) {
          final bytes = await sampleFile.readAsBytes();
          final fileName = '${card.uuid}_sample.jpg';
          archive.addFile(ArchiveFile(
            'samples/$fileName',
            bytes.length,
            bytes,
          ));
        }
      }
    }

    final zipEncoder = ZipEncoder();
    final zipBytes = zipEncoder.encode(archive);
    if (zipBytes.isEmpty) {
      throw const ExportFailure(ExportStage.save, 'Failed to create ZIP');
    }

    final zipFile = File(zipPath);
    await zipFile.writeAsBytes(zipBytes);
    return zipFile;
  }

  Future<int> importFromJson(String path) async {
    final file = File(path);
    if (!file.existsSync()) {
      throw FileOperationFailure('import', path, 'File not found');
    }

    final jsonStr = await file.readAsString();
    final jsonList = jsonDecode(jsonStr) as List;

    int count = 0;
    for (final item in jsonList) {
      final map = item as Map<String, dynamic>;

      if (map['typeIndex'] == null && map['type'] != null) {
        final typeStr = map['type'] as String;
        final type = PresetType.values.asNameMap()[typeStr] ?? PresetType.manual;
        map['typeIndex'] = type.index;
      }

      if (map['typeIndex'] == null) {
        map['typeIndex'] = PresetType.manual.index;
      }

      final isar = PresetCardIsarX.fromMap(map);

      final existing = await _isarDs.getByUuid(isar.uuid);
      if (existing != null) {
        isar.id = existing.id;
      }

      await _isarDs.put(isar);
      count++;
    }

    return count;
  }

  Future<int> importFromZip(String path) async {
    final zipFile = File(path);
    if (!zipFile.existsSync()) {
      throw FileOperationFailure('import', path, 'File not found');
    }

    final bytes = await zipFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final dir = await getApplicationDocumentsDirectory();
    final sampleDir = Directory('${dir.path}/../samples/');
    if (!sampleDir.existsSync()) {
      await sampleDir.create(recursive: true);
    }

    ArchiveFile? jsonFile;
    for (final file in archive) {
      if (file.name == 'presets.json') {
        jsonFile = file;
      } else if (file.name.startsWith('samples/')) {
        final fileName = file.name.replaceFirst('samples/', '');
        final samplePath = '${sampleDir.path}/$fileName';
        final outFile = File(samplePath);
        await outFile.writeAsBytes(file.content as List<int>);
      }
    }

    if (jsonFile == null) {
      throw FileOperationFailure('import', path, 'presets.json not found in ZIP');
    }

    final jsonStr = utf8.decode(jsonFile.content as List<int>);
    final jsonList = jsonDecode(jsonStr) as List;

    int count = 0;
    for (final item in jsonList) {
      final map = item as Map<String, dynamic>;

      if (map['typeIndex'] == null && map['type'] != null) {
        final typeStr = map['type'] as String;
        final type = PresetType.values.asNameMap()[typeStr] ?? PresetType.manual;
        map['typeIndex'] = type.index;
      }

      if (map['typeIndex'] == null) {
        map['typeIndex'] = PresetType.manual.index;
      }

      final isar = PresetCardIsarX.fromMap(map);

      final existing = await _isarDs.getByUuid(isar.uuid);
      if (existing != null) {
        isar.id = existing.id;
      }

      if (isar.sampleImagePath != null) {
        final fileName = '${isar.uuid}_sample.jpg';
        final localSamplePath = '${sampleDir.path}/$fileName';
        if (File(localSamplePath).existsSync()) {
          isar.sampleImagePath = localSamplePath;
        }
      }

      await _isarDs.put(isar);
      count++;
    }

    return count;
  }
}
