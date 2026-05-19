import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:camera_param_carrier/data/datasources/xiaomi_zip_builder.dart';
import 'package:camera_param_carrier/domain/models/xiaomi_preset.dart';
import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getTemporaryPath() async {
    return Directory.systemTemp.path;
  }
}

PresetCard _makeCard({
  String name = 'TestPreset',
  CameraParams? parameters,
  StyleParams? styleParams,
}) {
  return PresetCard(
    id: 1,
    uuid: 'test-uuid',
    name: name,
    type: PresetType.manual,
    tags: [],
    createdAt: DateTime(2024, 1, 1),
    updatedAt: DateTime(2024, 1, 1),
    parameters: parameters,
    styleParams: styleParams,
  );
}

Archive _decodeZipFile(File file) {
  final bytes = file.readAsBytesSync();
  return ZipDecoder().decodeBytes(bytes);
}

void main() {
  late XiaomiZipBuilder builder;

  setUp(() {
    PathProviderPlatform.instance = FakePathProviderPlatform();
    builder = XiaomiZipBuilder();
  });

  group('generateManualPresetZip', () {
    test('ZIP 包名格式 Manual_{author}_{timestamp}_{name}.zip', () async {
      final card = _makeCard(name: '夜景');
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
      );
      final fileName = file.uri.pathSegments.last;
      expect(fileName, startsWith('Manual_lin_'));
      expect(fileName, endsWith('_夜景.zip'));
    });

    test('ZIP 内包含 v_3 版本标识', () async {
      final card = _makeCard();
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
      );
      final archive = _decodeZipFile(file);
      final names = archive.files.map((f) => f.name).toList();
      expect(names, contains('v_3'));
    });

    test('ZIP 内包含 t 和 ac 空文件', () async {
      final card = _makeCard();
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
      );
      final archive = _decodeZipFile(file);
      final names = archive.files.map((f) => f.name).toList();
      expect(names, contains('t'));
      expect(names, contains('ac'));
    });

    test('ZIP 内 ISO 参数文件名正确', () async {
      final card = _makeCard(
        parameters: const CameraParams(iso: 1600),
      );
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
      );
      final archive = _decodeZipFile(file);
      final names = archive.files.map((f) => f.name).toList();
      expect(names, contains('p_pref_qc_camera_iso_key_1600'));
    });

    test('ZIP 内快门参数文件名正确（纳秒）', () async {
      final card = _makeCard(
        parameters: const CameraParams(shutterSpeed: '1/125'),
      );
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
      );
      final archive = _decodeZipFile(file);
      final names = archive.files.map((f) => f.name).toList();
      expect(names, contains('p_pref_qc_camera_exposuretime_key_8000000'));
    });

    test('所有文件大小为 0 字节', () async {
      final card = _makeCard(
        parameters: const CameraParams(iso: 400, shutterSpeed: '1/250'),
        styleParams: const StyleParams(tone: 50),
      );
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
      );
      final archive = _decodeZipFile(file);
      for (final f in archive) {
        final content = f.content as List<int>;
        expect(content.length, 0, reason: '文件 ${f.name} 应为 0 字节');
      }
    });
  });

  group('generateStylePresetZip', () {
    test('ZIP 包名格式 Style_{author}_{timestamp}_{name}.zip', () async {
      final card = _makeCard(name: '冷调');
      final file = await builder.generateStylePresetZip(
        card: card,
        author: 'lin',
      );
      final fileName = file.uri.pathSegments.last;
      expect(fileName, startsWith('Style_lin_'));
      expect(fileName, endsWith('_冷调.zip'));
    });

    test('ZIP 内包含 v_2 版本标识', () async {
      final card = _makeCard();
      final file = await builder.generateStylePresetZip(
        card: card,
        author: 'lin',
      );
      final archive = _decodeZipFile(file);
      final names = archive.files.map((f) => f.name).toList();
      expect(names, contains('v_2'));
    });
  });

  group('sorted 标记', () {
    test('sorted=true → 包名前有 !_ 前缀', () async {
      final card = _makeCard();
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
        sorted: true,
      );
      final fileName = file.uri.pathSegments.last;
      expect(fileName, startsWith('!_Manual_lin_'));
    });
  });

  group('中文预设名', () {
    test('预设名含中文 → ZIP 文件名保留中文', () async {
      final card = _makeCard(name: '夜景人像');
      final file = await builder.generateManualPresetZip(
        card: card,
        author: 'lin',
      );
      final fileName = file.uri.pathSegments.last;
      expect(fileName, contains('夜景人像'));
    });
  });

  group('parseZip', () {
    test('从 ZIP 文件名提取元数据正确', () async {
      final archive = Archive();
      archive.addFile(ArchiveFile('t', 0, Uint8List(0)));
      archive.addFile(ArchiveFile('ac', 0, Uint8List(0)));
      archive.addFile(ArchiveFile('v_3', 0, Uint8List(0)));
      archive.addFile(ArchiveFile(
          'p_pref_qc_camera_iso_key_800', 0, Uint8List(0)));

      final zipBytes = ZipEncoder().encode(archive);

      final tempDir = Directory.systemTemp.createTempSync('parse_test_');
      final zipFile = File('${tempDir.path}/Manual_lin_1704957679226_夜景.zip');
      await zipFile.writeAsBytes(zipBytes);

      try {
        final data = await builder.parseZip(zipFile);
        expect(data.type, XiaomiPresetType.manual);
        expect(data.author, 'lin');
        expect(data.timestamp, 1704957679226);
        expect(data.displayName, '夜景');
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('从 ZIP 内文件提取参数正确', () async {
      final archive = Archive();
      archive.addFile(ArchiveFile('t', 0, Uint8List(0)));
      archive.addFile(ArchiveFile('ac', 0, Uint8List(0)));
      archive.addFile(ArchiveFile('v_2', 0, Uint8List(0)));
      archive.addFile(ArchiveFile(
          'p_pref_qc_camera_iso_key_1600', 0, Uint8List(0)));
      archive.addFile(ArchiveFile(
          'p_pref_qc_camera_exposuretime_key_8000000', 0, Uint8List(0)));
      archive.addFile(ArchiveFile(
          'p_pref_qc_camera_style_tone_key_50', 0, Uint8List(0)));

      final zipBytes = ZipEncoder().encode(archive);

      final tempDir = Directory.systemTemp.createTempSync('parse_test_');
      final zipFile = File('${tempDir.path}/Style_lin_1704957679226_冷调.zip');
      await zipFile.writeAsBytes(zipBytes);

      try {
        final data = await builder.parseZip(zipFile);
        expect(data.type, XiaomiPresetType.style);
        expect(data.iso, 1600);
        expect(data.exposureTimeNs, 8000000);
        expect(data.tone, 50);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
