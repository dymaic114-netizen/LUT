import 'package:camera_param_carrier/domain/models/lut_item.dart';

abstract class LutRepository {
  Future<List<LutItem>> queryLuts({
    String? category,
    String? tag,
    String? keyword,
    bool? favorite,
  });

  Future<LutItem?> getByUuid(String uuid);

  Future<LutItem> importFromCube(String filePath, {String? category});

  Future<void> update(LutItem item);

  Future<void> delete(String uuid);

  Future<void> deleteAll(List<String> uuids);

  Future<String> generatePreview(String uuid, String sampleImagePath);

  Future<List<String>> getCategories();
}
