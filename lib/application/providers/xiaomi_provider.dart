import 'dart:io';

import 'package:camera_param_carrier/core/utils/crashlytics_helper.dart';
import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';
import 'package:camera_param_carrier/domain/models/xiaomi_preset.dart';
import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

part 'xiaomi_provider.g.dart';

@riverpod
class XiaomiImport extends _$XiaomiImport {
  @override
  AsyncValue<List<PresetCard>> build() => const AsyncData([]);

  Future<void> pickAndParseZip() async {
    state = const AsyncLoading();
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['zip'],
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        state = const AsyncData([]);
        return;
      }

      final cards = <PresetCard>[];
      final repository = ref.read(xiaomiRepositoryProvider);

      for (final platformFile in result.files) {
        if (platformFile.path == null) continue;
        final file = File(platformFile.path!);
        if (!await file.exists()) continue;

        try {
          final data = await repository.parseZip(platformFile.path!);
          final card = _xiaomiDataToPresetCard(data);
          cards.add(card);
        } catch (e, stack) {
          CrashlyticsHelper.recordError(e, stack,
              reason: 'parseZip: ${platformFile.name}');
        }
      }

      state = AsyncData(cards);
    } catch (e, stack) {
      CrashlyticsHelper.recordError(e, stack, reason: 'pickAndParseZip');
      state = AsyncError(e, stack);
    }
  }

  Future<int> importSelected(List<PresetCard> cards) async {
    final repository = ref.read(presetRepositoryProvider);
    var count = 0;
    for (final card in cards) {
      try {
        await repository.insert(card);
        count++;
      } catch (e, stack) {
        CrashlyticsHelper.recordError(e, stack, reason: 'importSelected');
      }
    }
    ref.invalidate(presetListProvider);
    ref.invalidate(presetTagsProvider);
    state = const AsyncData([]);
    return count;
  }

  PresetCard _xiaomiDataToPresetCard(XiaomiPresetData data) {
    final cameraParams = CameraParams(
      iso: data.iso,
      shutterSpeed: data.exposureTimeNs != null
          ? XiaomiParamsMapper.nanosecondsToShutterDisplay(
              data.exposureTimeNs!)
          : null,
      aperture: data.aperture != null
          ? 'f/${data.aperture!.toStringAsFixed(1)}'
          : null,
      exposureComp: data.exposureValue != null
          ? (data.exposureValue! > 0
              ? '+${data.exposureValue!.toStringAsFixed(1)}'
              : data.exposureValue!.toStringAsFixed(1))
          : null,
      whiteBalance: data.whiteBalance,
    );

    final hasStyle = data.tone != null ||
        data.colorTemp != null ||
        data.colorTone != null ||
        data.vibrance != null ||
        data.texture != null;

    final styleParams = hasStyle
        ? StyleParams(
            tone: data.tone,
            colorTemp: data.colorTemp,
            colorTone: data.colorTone,
            vibrance: data.vibrance,
            texture: data.texture,
          )
        : null;

    final now = DateTime.now();
    final uuid = const Uuid().v4();

    return PresetCard(
      id: 0,
      uuid: uuid,
      name: data.displayName.isNotEmpty ? data.displayName : '小米预设',
      type: data.type == XiaomiPresetType.style
          ? PresetType.style
          : PresetType.manual,
      tags: ['小米导入'],
      createdAt: now,
      updatedAt: now,
      parameters: cameraParams,
      styleParams: styleParams,
      notes: const PresetNotes(userNotes: '来自小米预设包'),
    );
  }
}

@riverpod
class XiaomiExport extends _$XiaomiExport {
  @override
  AsyncValue<String?> build() => const AsyncData(null);

  Future<void> exportZip(PresetCard card, String author) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(xiaomiRepositoryProvider);
      final zipPath = await repository.exportZip(card, author);

      await Share.shareXFiles(
        [XFile(zipPath)],
        subject: card.name,
      );

      state = AsyncData(zipPath);
    } catch (e, stack) {
      CrashlyticsHelper.recordError(e, stack, reason: 'exportZip');
      state = AsyncError(e, stack);
    }
  }
}
