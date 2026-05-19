import 'package:camera_param_carrier/app.dart';
import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/core/utils/file_cleanup_service.dart';
import 'package:camera_param_carrier/data/models/preset_card_isar.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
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
      await Isar.open([PresetCardIsarSchema], directory: dir.path);

  await FileCleanupService.cleanupTempFiles();

  await _initCrashlytics();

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

Future<void> _initCrashlytics() async {
  try {
    await Firebase.initializeApp();
    final crashlytics = FirebaseCrashlytics.instance;

    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    await crashlytics.setCrashlyticsCollectionEnabled(kReleaseMode);
  } catch (_) {
    FlutterError.onError = (details) {
      debugPrint('FlutterError: ${details.exceptionAsString()}');
      debugPrint('Stack trace: ${details.stack}');
    };
  }
}
