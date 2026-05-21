import 'package:camera_param_carrier/domain/models/param_search_query.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';

// MVP: 接口直接使用 domain/models 中的纯 Dart 模型（PresetCard 等），
// 未做 Domain-Data 模型隔离。若未来迁移数据库，需同步修改此接口及所有调用方。
abstract class PresetRepository {
  Future<List<PresetCard>> queryPresets({
    PresetType? type,
    List<String>? tags,
  });

  Future<PresetCard?> getByUuid(String uuid);

  Future<PresetCard> insert(PresetCard card);

  Future<void> update(PresetCard card);

  Future<void> delete(String uuid);

  Future<void> deleteAll(List<String> uuids);

  Future<List<String>> getAllTags();

  Future<List<PresetCard>> searchByParams(ParamSearchQuery query);
}
