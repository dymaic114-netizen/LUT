import 'package:camera_param_carrier/data/datasources/file_datasource.dart';
import 'package:camera_param_carrier/data/datasources/isar_datasource.dart';
import 'package:camera_param_carrier/data/datasources/lut_datasource.dart';
import 'package:camera_param_carrier/data/models/lut_item_isar.dart';
import 'package:camera_param_carrier/data/models/preset_card_isar.dart';
import 'package:camera_param_carrier/data/repositories/exif_repository_impl.dart';
import 'package:camera_param_carrier/data/repositories/preset_repository_impl.dart';
import 'package:camera_param_carrier/data/repositories/xiaomi_repository_impl.dart';
import 'package:camera_param_carrier/domain/repositories/exif_repository.dart';
import 'package:camera_param_carrier/domain/repositories/preset_repository.dart';
import 'package:camera_param_carrier/domain/repositories/xiaomi_repository.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

@Riverpod(keepAlive: true)
Future<Isar> isar(IsarRef ref) async {
  final dir = await getApplicationDocumentsDirectory();
  final instance = Isar.getInstance();
  if (instance != null) return instance;
  return Isar.open([PresetCardIsarSchema, LutItemIsarSchema], directory: dir.path);
}

@Riverpod(keepAlive: true)
IsarDataSource isarDataSource(IsarDataSourceRef ref) {
  return IsarDataSource(ref.watch(isarProvider).requireValue);
}

@Riverpod(keepAlive: true)
FileDataSource fileDataSource(FileDataSourceRef ref) {
  return FileDataSource();
}

@Riverpod(keepAlive: true)
PresetRepository presetRepository(PresetRepositoryRef ref) {
  return PresetRepositoryImpl(
    ref.watch(isarDataSourceProvider),
    ref.watch(fileDataSourceProvider),
  );
}

@Riverpod(keepAlive: true)
ExifRepository exifRepository(ExifRepositoryRef ref) {
  return ExifRepositoryImpl();
}

@Riverpod(keepAlive: true)
XiaomiRepository xiaomiRepository(XiaomiRepositoryRef ref) {
  return XiaomiRepositoryImpl();
}
