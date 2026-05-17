import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:camera_param_carrier/data/models/preset_card_isar.dart';
import 'package:isar/isar.dart';

class IsarDataSource {
  IsarDataSource(this._isar);

  final Isar _isar;

  Future<List<PresetCardIsar>> query({
    int? typeIndex,
    List<String>? tags,
  }) async {
    try {
      if (typeIndex == null && (tags == null || tags.isEmpty)) {
        return _isar.presetCardIsars.where().findAll();
      }

      if (typeIndex != null && (tags == null || tags.isEmpty)) {
        return _isar.presetCardIsars
            .filter()
            .typeIndexEqualTo(typeIndex)
            .findAll();
      }

      if (typeIndex == null && tags != null && tags.isNotEmpty) {
        return _buildTagsQuery(tags).findAll();
      }

      return _buildTagsQuery(tags!)
          .typeIndexEqualTo(typeIndex!)
          .findAll();
    } catch (e) {
      throw DatabaseFailure('query', e);
    }
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      _buildTagsQuery(List<String> tags) {
    var qb = _isar.presetCardIsars.filter().tagsElementEqualTo(tags.first);
    for (var i = 1; i < tags.length; i++) {
      qb = qb.tagsElementEqualTo(tags[i]);
    }
    return qb;
  }

  Future<PresetCardIsar?> getByUuid(String uuid) async {
    try {
      return _isar.presetCardIsars.filter().uuidEqualTo(uuid).findFirst();
    } catch (e) {
      throw DatabaseFailure('getByUuid', e);
    }
  }

  Future<Id> put(PresetCardIsar card) async {
    try {
      return _isar.writeTxn(() => _isar.presetCardIsars.put(card));
    } catch (e) {
      throw DatabaseFailure('put', e);
    }
  }

  Future<void> deleteById(Id id) async {
    try {
      await _isar.writeTxn(() => _isar.presetCardIsars.delete(id));
    } catch (e) {
      throw DatabaseFailure('deleteById', e);
    }
  }

  Future<List<PresetCardIsar>> getAll() async {
    try {
      return _isar.presetCardIsars.where().findAll();
    } catch (e) {
      throw DatabaseFailure('getAll', e);
    }
  }

  Future<Map<String, int>> getTagFrequency() async {
    try {
      final all = await getAll();
      final freq = <String, int>{};
      for (final card in all) {
        for (final tag in card.tags) {
          freq[tag] = (freq[tag] ?? 0) + 1;
        }
      }
      return freq;
    } catch (e) {
      throw DatabaseFailure('getTagFrequency', e);
    }
  }
}
