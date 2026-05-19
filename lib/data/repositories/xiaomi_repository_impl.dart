import 'dart:io';

import 'package:camera_param_carrier/data/datasources/xiaomi_zip_builder.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/models/xiaomi_preset.dart';
import 'package:camera_param_carrier/domain/repositories/xiaomi_repository.dart';

class XiaomiRepositoryImpl implements XiaomiRepository {
  final _zipBuilder = XiaomiZipBuilder();

  @override
  Future<XiaomiPresetData> parseZip(String zipFilePath) async {
    return _zipBuilder.parseZip(File(zipFilePath));
  }

  @override
  Future<String> exportZip(PresetCard card, String author) async {
    final File zipFile;
    if (card.type == PresetType.style) {
      zipFile = await _zipBuilder.generateStylePresetZip(
        card: card,
        author: author,
      );
    } else {
      zipFile = await _zipBuilder.generateManualPresetZip(
        card: card,
        author: author,
      );
    }
    return zipFile.path;
  }
}
