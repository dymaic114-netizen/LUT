import 'package:camera_param_carrier/application/providers/preset_filter_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PresetFilterState', () {
    test('默认状态 typeFilter=null, tagFilters=空列表', () {
      const state = PresetFilterState();

      expect(state.typeFilter, isNull);
      expect(state.tagFilters, isEmpty);
    });

    test('setTypeFilter(PresetType.manual) 正确设置', () {
      const state = PresetFilterState();
      final updated = state.copyWith(typeFilter: PresetType.manual);

      expect(updated.typeFilter, PresetType.manual);
      expect(updated.tagFilters, isEmpty);
    });

    test('setTypeFilter(null) 正确清除为 null（sentinel 机制）', () {
      final state = const PresetFilterState().copyWith(typeFilter: PresetType.manual);
      final cleared = state.copyWith(typeFilter: null);

      expect(cleared.typeFilter, isNull);
    });

    test('setTagFilters 正确替换标签', () {
      const state = PresetFilterState();
      final updated = state.copyWith(tagFilters: ['人像', '街拍']);

      expect(updated.tagFilters, ['人像', '街拍']);
      expect(updated.typeFilter, isNull);
    });
  });
}
