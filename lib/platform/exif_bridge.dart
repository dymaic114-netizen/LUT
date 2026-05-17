import 'package:camera_param_carrier/core/failures/app_failure.dart';
import 'package:flutter/services.dart';

class ExifBridge {
  static const _channel = MethodChannel('exif_bridge');

  static Future<Map<String, String>> readExif(String path) async {
    try {
      final result = await _channel.invokeMethod<Map>('readExif', {
        'path': path,
      });
      return Map<String, String>.from(result!);
    } on PlatformException catch (e) {
      throw ExifParseFailure(path, e.message ?? 'Platform channel error');
    }
  }
}
