import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_filter_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'preset_provider.g.dart';

@riverpod
class PresetList extends _$PresetList {
  @override
  Future<List<PresetCard>> build() async {
    final filter = ref.watch(presetFilterProvider);
    final repository = ref.watch(presetRepositoryProvider);
    return repository.queryPresets(
      type: filter.typeFilter,
      tags: filter.tagFilters,
    );
  }
}

@riverpod
class PresetDetail extends _$PresetDetail {
  @override
  Future<PresetCard?> build(String uuid) async {
    final repository = ref.watch(presetRepositoryProvider);
    return repository.getByUuid(uuid);
  }

  Future<void> updateCard(PresetCard card) async {
    final repository = ref.read(presetRepositoryProvider);
    await repository.update(card);
    state = AsyncData(card);
    ref.invalidate(presetListProvider);
  }

  Future<void> deleteCard() async {
    final card = state.value;
    if (card == null) return;
    final repository = ref.read(presetRepositoryProvider);
    await repository.delete(card.uuid);
    ref.invalidate(presetListProvider);
  }
}

@riverpod
class PresetBatchDelete extends _$PresetBatchDelete {
  @override
  Future<void> build() async {}

  Future<void> deleteAll(List<String> uuids) async {
    final repository = ref.read(presetRepositoryProvider);
    await repository.deleteAll(uuids);
    ref.invalidate(presetListProvider);
    ref.invalidate(presetTagsProvider);
  }
}

@riverpod
class PresetTags extends _$PresetTags {
  @override
  Future<List<String>> build() async {
    final repository = ref.watch(presetRepositoryProvider);
    return repository.getAllTags();
  }
}
