import 'dart:io';

import 'package:camera_param_carrier/data/datasources/lut_datasource.dart';
import 'package:camera_param_carrier/data/models/lut_item_isar.dart';
import 'package:camera_param_carrier/data/services/lut_parser.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:camera_param_carrier/domain/repositories/lut_repository.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class LutRepositoryImpl implements LutRepository {
  LutRepositoryImpl(this._lutDs);

  final LutDataSource _lutDs;

  @override
  Future<List<LutItem>> queryLuts({
    String? category,
    String? tag,
    String? keyword,
    bool? favorite,
  }) async {
    final results = await _lutDs.query(
      category: category,
      tag: tag,
      keyword: keyword,
      favorite: favorite,
    );
    return results.map((e) => e.toDomain()).toList();
  }

  @override
  Future<LutItem?> getByUuid(String uuid) async {
    final isar = await _lutDs.getByUuid(uuid);
    return isar?.toDomain();
  }

  @override
  Future<LutItem> importFromCube(String filePath, {String? category}) async {
    final metadata = await LutParser.parseMetadata(filePath);

    final uuid = const Uuid().v4();
    final dir = await getApplicationDocumentsDirectory();
    final lutsDir = Directory('${dir.path}/luts');
    if (!lutsDir.existsSync()) {
      await lutsDir.create(recursive: true);
    }

    final fileName = filePath.split(Platform.pathSeparator).last;
    final targetPath = '${lutsDir.path}/${uuid}_$fileName';
    await File(filePath).copy(targetPath);

    final name = metadata.name ??
        fileName.replaceAll(RegExp(r'\.cube$', caseSensitive: false), '');
    final now = DateTime.now();

    final item = LutItem(
      id: Isar.autoIncrement,
      uuid: uuid,
      name: name,
      author: metadata.author,
      description: metadata.description,
      cubeFilePath: targetPath,
      lutSize: metadata.size,
      category: category ?? '未分类',
      tags: [],
      isFavorite: false,
      sourceType: 'imported',
      createdAt: now,
      updatedAt: now,
    );

    final isarId = await _lutDs.put(LutItemIsarX.fromDomain(item));
    return item.copyWith(id: isarId);
  }

  @override
  Future<void> update(LutItem item) async {
    await _lutDs
        .put(LutItemIsarX.fromDomain(item.copyWith(updatedAt: DateTime.now())));
  }

  @override
  Future<void> delete(String uuid) async {
    final isar = await _lutDs.getByUuid(uuid);
    if (isar == null) return;
    final item = isar.toDomain();

    await _deleteFile(item.cubeFilePath);
    await _deleteFile(item.previewPath);
    await _deleteFile(item.thumbnailPath);
    await _lutDs.deleteById(item.id);
  }

  @override
  Future<void> deleteAll(List<String> uuids) async {
    for (final uuid in uuids) {
      await delete(uuid);
    }
  }

  @override
  Future<String> generatePreview(String uuid, String sampleImagePath) async {
    final item = await getByUuid(uuid);
    if (item == null) throw Exception('LUT not found: $uuid');

    // Copy reference image to app directory — real-time shader renders LUT effect
    final dir = await getApplicationDocumentsDirectory();
    final previewsDir = Directory('${dir.path}/lut_previews');
    if (!previewsDir.existsSync()) {
      await previewsDir.create(recursive: true);
    }

    final ext = sampleImagePath.split('.').last;
    final targetPath = '${previewsDir.path}/${uuid}.$ext';
    await File(sampleImagePath).copy(targetPath);

    await update(item.copyWith(previewPath: targetPath));
    return targetPath;
  }

  @override
  Future<List<String>> getCategories() async {
    return _lutDs.getAllCategories();
  }

  Future<void> _deleteFile(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
