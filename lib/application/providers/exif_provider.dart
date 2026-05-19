import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'exif_provider.g.dart';

@riverpod
class ExifParse extends _$ExifParse {
  @override
  AsyncValue<CameraParams?> build() => const AsyncData(null);

  Future<void> parseExif(String filePath) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(exifRepositoryProvider);
      final params = await repository.parseExif(filePath);
      state = AsyncData(params);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
