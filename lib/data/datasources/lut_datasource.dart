import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:camera_param_carrier/data/models/lut_item_isar.dart';
import 'package:isar/isar.dart';

class LutDataSource {
  LutDataSource(this._isar);

  final Isar _isar;

  Future<List<LutItemIsar>> query({
    String? category,
    String? tag,
    String? keyword,
    bool? favorite,
  }) async {
    try {
      final all = await _isar.lutItemIsars
          .where()
          .sortByCreatedAtDesc()
          .findAll();

      return all.where((item) {
        if (category != null && item.category != category) return false;
        if (tag != null && !item.tags.contains(tag)) return false;
        if (favorite == true && !item.isFavorite) return false;
        if (keyword != null && keyword.isNotEmpty) {
          final q = keyword.toLowerCase();
          final matches = item.name.toLowerCase().contains(q) ||
              (item.author?.toLowerCase().contains(q) ?? false) ||
              (item.description?.toLowerCase().contains(q) ?? false) ||
              item.tags.any((t) => t.toLowerCase().contains(q));
          if (!matches) return false;
        }
        return true;
      }).toList();
    } catch (e) {
      throw DatabaseFailure('lutQuery', e);
    }
  }

  Future<LutItemIsar?> getByUuid(String uuid) async {
    try {
      return _isar.lutItemIsars.filter().uuidEqualTo(uuid).findFirst();
    } catch (e) {
      throw DatabaseFailure('lutGetByUuid', e);
    }
  }

  Future<Id> put(LutItemIsar item) async {
    try {
      return _isar.writeTxn(() => _isar.lutItemIsars.put(item));
    } catch (e) {
      throw DatabaseFailure('lutPut', e);
    }
  }

  Future<void> deleteById(Id id) async {
    try {
      await _isar.writeTxn(() => _isar.lutItemIsars.delete(id));
    } catch (e) {
      throw DatabaseFailure('lutDeleteById', e);
    }
  }

  Future<void> deleteByUuid(String uuid) async {
    try {
      final item = await getByUuid(uuid);
      if (item != null) {
        await deleteById(item.id);
      }
    } catch (e) {
      throw DatabaseFailure('lutDeleteByUuid', e);
    }
  }

  Future<List<String>> getAllCategories() async {
    try {
      final all = await _isar.lutItemIsars.where().findAll();
      return all.map((e) => e.category).toSet().toList()..sort();
    } catch (e) {
      throw DatabaseFailure('lutGetAllCategories', e);
    }
  }

  Future<List<String>> getAllTags() async {
    try {
      final all = await _isar.lutItemIsars.where().findAll();
      final tags = <String>{};
      for (final item in all) {
        tags.addAll(item.tags);
      }
      return tags.toList()..sort();
    } catch (e) {
      throw DatabaseFailure('lutGetAllTags', e);
    }
  }
}
