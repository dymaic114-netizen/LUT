import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class ReferenceImage {
  static const _assetPath = 'assets/images/reference.jpg';
  static const _fileName = 'reference.jpg';

  static String? _cachedPath;

  /// Get the file system path to the reference image.
  /// Copies from assets on first call, returns cached path afterward.
  static Future<String?> getPath() async {
    if (_cachedPath != null && File(_cachedPath!).existsSync()) {
      return _cachedPath;
    }

    final dir = await getApplicationDocumentsDirectory();
    final targetPath = '${dir.path}/$_fileName';

    // If already copied before
    if (File(targetPath).existsSync()) {
      _cachedPath = targetPath;
      return targetPath;
    }

    // Copy from assets — only if the asset actually exists
    try {
      final bytes = await rootBundle.load(_assetPath);
      await File(targetPath).writeAsBytes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      _cachedPath = targetPath;
      return targetPath;
    } catch (_) {
      // Asset not yet provided by user
      return null;
    }
  }
}
