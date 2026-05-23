import 'package:camera_param_carrier/data/models/lut_item_isar.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

@Riverpod(keepAlive: true)
Future<Isar> isar(IsarRef ref) async {
  final dir = await getApplicationDocumentsDirectory();
  final instance = Isar.getInstance();
  if (instance != null) return instance;
  return Isar.open([LutItemIsarSchema], directory: dir.path);
}
