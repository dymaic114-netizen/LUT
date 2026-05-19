import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/xiaomi_preset.dart';

abstract class XiaomiRepository {
  Future<XiaomiPresetData> parseZip(String zipFilePath);
  Future<String> exportZip(PresetCard card, String author);
}
