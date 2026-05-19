import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/data/services/backup_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'backup_provider.g.dart';

@riverpod
class BackupExport extends _$BackupExport {
  @override
  AsyncValue<String?> build() => const AsyncData(null);

  Future<void> exportLightweight() async {
    state = const AsyncLoading();
    try {
      final isarDs = ref.read(isarDataSourceProvider);
      final service = BackupService(isarDs);
      final cards = await isarDs.query();
      final file = await service.exportLightweight(cards);
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: '预设参数备份',
      );
      state = AsyncData(file.path);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> exportFull() async {
    state = const AsyncLoading();
    try {
      final isarDs = ref.read(isarDataSourceProvider);
      final service = BackupService(isarDs);
      final cards = await isarDs.query();
      final file = await service.exportFull(cards);
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: '预设参数完整备份',
      );
      state = AsyncData(file.path);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

@riverpod
class BackupImport extends _$BackupImport {
  @override
  AsyncValue<int?> build() => const AsyncData(null);

  Future<void> importBackup() async {
    state = const AsyncLoading();
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );
      if (result == null || result.files.isEmpty) {
        state = const AsyncData(null);
        return;
      }

      final filePath = result.files.first.path;
      if (filePath == null) {
        state = const AsyncData(null);
        return;
      }

      final isarDs = ref.read(isarDataSourceProvider);
      final service = BackupService(isarDs);
      final fileName = result.files.first.name.toLowerCase();

      int count;
      if (fileName.endsWith('.zip')) {
        count = await service.importFromZip(filePath);
      } else if (fileName.endsWith('.json')) {
        count = await service.importFromJson(filePath);
      } else {
        state = AsyncError(
          ArgumentError('不支持的文件格式，请选择 .json 或 .zip 文件'),
          StackTrace.current,
        );
        return;
      }

      ref.invalidate(presetListProvider);
      ref.invalidate(presetTagsProvider);
      state = AsyncData(count);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
