import 'dart:io';

import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/core/constants/reference_image.dart';
import 'package:camera_param_carrier/core/utils/zip_category_resolver.dart';
import 'package:camera_param_carrier/data/datasources/lut_datasource.dart';
import 'package:camera_param_carrier/data/repositories/lut_repository_impl.dart';
import 'package:camera_param_carrier/data/services/lut_exporter.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:camera_param_carrier/domain/models/zip_preview_entry.dart';
import 'package:camera_param_carrier/domain/repositories/lut_repository.dart';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'lut_provider.g.dart';

@Riverpod(keepAlive: true)
LutRepository lutRepository(LutRepositoryRef ref) {
  final isar = ref.watch(isarProvider).requireValue;
  return LutRepositoryImpl(LutDataSource(isar));
}

@riverpod
class LutList extends _$LutList {
  @override
  Future<List<LutItem>> build() async {
    final repository = ref.watch(lutRepositoryProvider);
    return repository.queryLuts();
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

@riverpod
class LutDetail extends _$LutDetail {
  @override
  Future<LutItem?> build(String uuid) async {
    final repository = ref.watch(lutRepositoryProvider);
    return repository.getByUuid(uuid);
  }

  Future<void> toggleFavorite() async {
    final item = state.value;
    if (item == null) return;
    final repository = ref.read(lutRepositoryProvider);
    await repository.update(item.copyWith(isFavorite: !item.isFavorite));
    ref.invalidateSelf();
    ref.invalidate(lutListProvider);
  }

  Future<void> updateItem(LutItem item) async {
    final repository = ref.read(lutRepositoryProvider);
    await repository.update(item);
    state = AsyncData(item);
    ref.invalidate(lutListProvider);
  }

  Future<void> deleteItem() async {
    final item = state.value;
    if (item == null) return;
    final repository = ref.read(lutRepositoryProvider);
    await repository.delete(item.uuid);
    ref.invalidate(lutListProvider);
  }

  Future<void> generatePreview(String sampleImagePath) async {
    final item = state.value;
    if (item == null) return;
    final repository = ref.read(lutRepositoryProvider);
    await repository.generatePreview(item.uuid, sampleImagePath);
    ref.invalidateSelf();
    ref.invalidate(lutListProvider);
  }
}

@riverpod
class LutImport extends _$LutImport {
  @override
  Future<void> build() async {}

  Future<List<LutItem>> importFromFiles({
    String? category,
    List<String>? cubePaths,
  }) async {
    List<String> paths;

    if (cubePaths != null && cubePaths.isNotEmpty) {
      paths = cubePaths;
    } else {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return [];
      paths = result.files
          .map((f) => f.path)
          .whereType<String>()
          .where((p) {
            final ext = p.split('.').last.toLowerCase();
            return ext == 'cube' || ext == 'zip';
          })
          .toList();
    }

    state = const AsyncLoading();
    final repository = ref.read(lutRepositoryProvider);
    final items = <LutItem>[];

    try {
      for (final path in paths) {
        if (path.toLowerCase().endsWith('.cube')) {
          final item = await repository.importFromCube(path, category: category);
          // 生成渐变缩略图
          try {
            final thumbPath = await LutExporter.generateGradientThumbnail(path);
            await repository.update(item.copyWith(thumbnailPath: thumbPath));
          } catch (e) {
            debugPrint('缩略图生成失败: $e');
          }
          // 用参考图自动生成预览
          try {
            final refPath = await ReferenceImage.getPath();
            if (refPath != null) {
              await repository.generatePreview(item.uuid, refPath);
            }
          } catch (e) {
            debugPrint('参考图预览生成失败: $e');
          }
          items.add(item);
        } else if (path.toLowerCase().endsWith('.zip')) {
          final zipItems = await _importZip(path, category: category);
          items.addAll(zipItems);
        }
      }

      state = const AsyncData(null);
      ref.invalidate(lutListProvider);
      ref.invalidate(lutCategoriesProvider);
    } catch (e, st) {
      state = AsyncError(e, st);
    }

    return items;
  }

  /// 扫描 ZIP 文件，返回分类预览列表（不执行导入）
  Future<List<ZipPreviewEntry>> scanZip(String zipPath) async {
    final entries = <ZipPreviewEntry>[];
    try {
      final bytes = await File(zipPath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      final tempDir = Directory.systemTemp.createTempSync('lut_scan_');

      for (final file in archive) {
        if (!file.isFile) continue;
        if (!file.name.toLowerCase().endsWith('.cube')) continue;

        // 解压到临时目录供后续导入用
        final outputPath = '${tempDir.path}/${file.name.split('/').last}';
        await File(outputPath).writeAsBytes(file.content as List<int>);

        final category = ZipCategoryResolver.resolve(file.name);
        final fileName = file.name.split('/').last;

        entries.add(ZipPreviewEntry(
          fileName: fileName,
          archivePath: file.name,
          inferredCategory: category,
        ));
      }
    } catch (e) {
      debugPrint('Failed to scan ZIP: $e');
    }
    return entries;
  }

  /// 根据用户确认后的列表批量导入
  Future<List<LutItem>> importFromZipPreview(
    String zipPath,
    List<ZipPreviewEntry> entries,
  ) async {
    state = const AsyncLoading();
    final repository = ref.read(lutRepositoryProvider);
    final items = <LutItem>[];

    try {
      final selectedEntries = entries.where((e) => e.selected).toList();
      if (selectedEntries.isEmpty) {
        state = const AsyncData(null);
        return items;
      }

      // 解压 ZIP 到临时目录
      final bytes = await File(zipPath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);
      final tempDir = Directory.systemTemp.createTempSync('lut_import_');

      // 写入所有 .cube 文件到临时目录
      final fileMap = <String, String>{};
      for (final file in archive) {
        if (!file.isFile) continue;
        if (!file.name.toLowerCase().endsWith('.cube')) continue;
        final outputName = file.name.split('/').last;
        final outputPath = '${tempDir.path}/$outputName';
        await File(outputPath).writeAsBytes(file.content as List<int>);
        fileMap[outputName] = outputPath;
      }

      for (final entry in selectedEntries) {
        final cubePath = fileMap[entry.fileName];
        if (cubePath == null) continue;

        try {
          final item = await repository.importFromCube(
            cubePath,
            category: entry.userCategory,
          );
          // 生成渐变缩略图
          try {
            final thumbPath = await LutExporter.generateGradientThumbnail(cubePath);
            await repository.update(item.copyWith(thumbnailPath: thumbPath));
          } catch (e) {
            debugPrint('缩略图生成失败: $e');
          }
          // 用参考图自动生成预览
          try {
            final refPath = await ReferenceImage.getPath();
            if (refPath != null) {
              await repository.generatePreview(item.uuid, refPath);
            }
          } catch (e) {
            debugPrint('参考图预览生成失败: $e');
          }
          items.add(item);
        } catch (e) {
          debugPrint('Failed to import ${entry.fileName}: $e');
        }
      }

      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}

      state = const AsyncData(null);
      ref.invalidate(lutListProvider);
      ref.invalidate(lutCategoriesProvider);
    } catch (e, st) {
      state = AsyncError(e, st);
    }

    return items;
  }

  Future<List<LutItem>> _importZip(String zipPath, {String? category}) async {
    final repository = ref.read(lutRepositoryProvider);
    final items = <LutItem>[];

    try {
      final bytes = await File(zipPath).readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      final tempDir = Directory.systemTemp.createTempSync('lut_import_');

      for (final file in archive) {
        if (!file.isFile) continue;
        if (!file.name.toLowerCase().endsWith('.cube')) continue;

        final outputPath = '${tempDir.path}/${file.name.split('/').last}';
        await File(outputPath).writeAsBytes(file.content as List<int>);

        try {
          final item =
              await repository.importFromCube(outputPath, category: category);
          try {
            final thumbPath =
                await LutExporter.generateGradientThumbnail(outputPath);
            await repository.update(item.copyWith(thumbnailPath: thumbPath));
          } catch (e) {
            debugPrint('缩略图生成失败: $e');
          }
          // 用参考图自动生成预览
          try {
            final refPath = await ReferenceImage.getPath();
            if (refPath != null) {
              await repository.generatePreview(item.uuid, refPath);
            }
          } catch (e) {
            debugPrint('参考图预览生成失败: $e');
          }
          items.add(item);
        } catch (e) {
          debugPrint('Failed to import ${file.name}: $e');
        }
      }

      try {
        await tempDir.delete(recursive: true);
      } catch (_) {}
    } catch (e) {
      debugPrint('Failed to parse ZIP: $e');
    }

    return items;
  }
}

@riverpod
class LutExport extends _$LutExport {
  @override
  Future<void> build() async {}

  Future<void> exportSingle(LutItem item) async {
    await LutExporter.exportSingleCube(item.cubeFilePath, name: item.name);
  }

  Future<void> exportAsZip(List<LutItem> items, {String? packName}) async {
    state = const AsyncLoading();
    try {
      final paths = items.map((i) => i.cubeFilePath).toList();
      await LutExporter.exportAsZip(paths, packName: packName);
      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

@riverpod
class LutCategories extends _$LutCategories {
  @override
  Future<List<String>> build() async {
    final repository = ref.watch(lutRepositoryProvider);
    return repository.getCategories();
  }
}
