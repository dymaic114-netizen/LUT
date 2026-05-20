import 'package:camera_param_carrier/app.dart';
import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/core/utils/file_cleanup_service.dart';
import 'package:camera_param_carrier/data/models/lut_item_isar.dart';
import 'package:camera_param_carrier/data/models/preset_card_isar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  _configureImageCache();

  final dir = await getApplicationDocumentsDirectory();
  final isar = Isar.getInstance() ??
      await Isar.open([PresetCardIsarSchema, LutItemIsarSchema], directory: dir.path);

  await FileCleanupService.cleanupTempFiles();

  _initErrorHandling();

  runApp(
    ProviderScope(
      overrides: [isarProvider.overrideWith((ref) async => isar)],
      child: const App(),
    ),
  );
}

void _configureImageCache() {
  final imageCache = PaintingBinding.instance.imageCache;
  imageCache.maximumSize = 100;
  imageCache.maximumSizeBytes = 50 * 1024 * 1024;
}

void _initErrorHandling() {
  // TODO: Firebase 接入后替换为 Crashlytics
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (kReleaseMode) {
      debugPrint('FlutterError: ${details.exceptionAsString()}');
      debugPrint('Stack: ${details.stack}');
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('PlatformError: $error');
    return true;
  };
}
