import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'preset_filter_provider.g.dart';

class PresetFilterState {
  const PresetFilterState({this.typeFilter, this.tagFilters = const []});

  static const _sentinel = Object();

  final PresetType? typeFilter;
  final List<String> tagFilters;

  PresetFilterState copyWith({
    Object? typeFilter = _sentinel,
    List<String>? tagFilters,
  }) {
    return PresetFilterState(
      typeFilter: identical(typeFilter, _sentinel)
          ? this.typeFilter
          : typeFilter as PresetType?,
      tagFilters: tagFilters ?? this.tagFilters,
    );
  }
}

@riverpod
class PresetFilter extends _$PresetFilter {
  @override
  PresetFilterState build() => const PresetFilterState();

  void setTypeFilter(PresetType? type) =>
      state = state.copyWith(typeFilter: type);

  void setTagFilters(List<String> tags) =>
      state = state.copyWith(tagFilters: tags);
}
