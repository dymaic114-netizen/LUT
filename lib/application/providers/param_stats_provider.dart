import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/data/services/param_stats_service.dart';
import 'package:camera_param_carrier/domain/repositories/preset_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'param_stats_provider.g.dart';

@riverpod
Future<ParamStats> paramStats(ParamStatsRef ref) async {
  final repository = ref.watch(presetRepositoryProvider);
  final allCards = await repository.queryPresets();
  return ParamStatsService.compute(allCards);
}
