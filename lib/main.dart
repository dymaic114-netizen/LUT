import 'package:camera_param_carrier/app.dart';
import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/core/utils/file_cleanup_service.dart';
import 'package:camera_param_carrier/data/models/preset_card_isar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();
  final isar = Isar.getInstance() ??
      await Isar.open([PresetCardIsarSchema], directory: dir.path);

  await FileCleanupService.cleanupTempFiles();

  FlutterError.onError = (details) {
    debugPrint('FlutterError: ${details.exceptionAsString()}');
    debugPrint('Stack trace: ${details.stack}');
  };

  runApp(
    ProviderScope(
      overrides: [isarProvider.overrideWith((ref) async => isar)],
      child: const App(),
    ),
  );
}
