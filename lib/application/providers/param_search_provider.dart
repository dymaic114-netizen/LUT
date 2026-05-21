import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/data/datasources/isar_datasource.dart';
import 'package:camera_param_carrier/data/repositories/preset_repository_impl.dart';
import 'package:camera_param_carrier/domain/models/param_search_query.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/repositories/preset_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'param_search_provider.g.dart';

@Riverpod(keepAlive: true)
PresetRepository presetSearchRepository(PresetSearchRepositoryRef ref) {
  final isar = ref.watch(isarProvider).requireValue;
  final fileDs = ref.watch(fileDataSourceProvider);
  return PresetRepositoryImpl(IsarDataSource(isar), fileDs);
}

@riverpod
class ParamSearchQueryNotifier extends _$ParamSearchQueryNotifier {
  @override
  ParamSearchQuery build() => const ParamSearchQuery();

  void updateQuery(ParamSearchQuery query) {
    state = query;
  }

  void reset() {
    state = const ParamSearchQuery();
  }
}

@riverpod
Future<List<PresetCard>> paramSearchResults(ParamSearchResultsRef ref) async {
  final query = ref.watch(paramSearchQueryNotifierProvider);
  if (!query.hasAnyFilter) return [];
  final repository = ref.watch(presetSearchRepositoryProvider);
  return repository.searchByParams(query);
}
