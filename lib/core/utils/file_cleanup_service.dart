import 'dart:io';

import 'package:path_provider/path_provider.dart';

class FileCleanupService {
  static Future<void> cleanupTempFiles() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final now = DateTime.now();
      const staleThreshold = Duration(hours: 24);

      await for (final entity in tempDir.list()) {
        if (entity is File) {
          final stat = await entity.stat();
          if (now.difference(stat.modified) > staleThreshold) {
            await entity.delete();
          }
        }
      }
    } catch (_) {}
  }
}
