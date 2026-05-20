import 'dart:io';

import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/data/datasources/lut_datasource.dart';
import 'package:camera_param_carrier/data/repositories/lut_repository_impl.dart';
import 'package:camera_param_carrier/data/services/lut_export_service.dart';
import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:camera_param_carrier/domain/repositories/lut_repository.dart';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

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
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['cube', 'zip'],
      allowMultiple: true,
    );

    if (result == null || result.files.isEmpty) return [];

    state = const AsyncLoading();
    final repository = ref.read(lutRepositoryProvider);
    final items = <LutItem>[];

    try {
      for (final file in result.files) {
        final path = file.path;
        if (path == null) continue;

        if (path.toLowerCase().endsWith('.cube')) {
          final item = await repository.importFromCube(path, category: category);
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
    final file = File(item.cubeFilePath);
    if (!await file.exists()) return;
    await Share.shareXFiles([XFile(item.cubeFilePath)], text: item.name);
  }

  Future<void> exportAsZip(List<LutItem> items, {String? packName}) async {
    state = const AsyncLoading();
    try {
      final zipPath = await LutExportService.exportToZip(items, packName: packName);
      await Share.shareXFiles([XFile(zipPath)], text: packName ?? 'LUT Pack');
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
