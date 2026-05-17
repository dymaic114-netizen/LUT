import 'package:flutter/services.dart';

class MemoryBridge {
  static const _channel = MethodChannel('memory_info');

  static Future<int> getAvailableMemoryMB() async {
    try {
      return await _channel.invokeMethod<int>('getAvailableMemory') ?? 200;
    } catch (_) {
      return 200;
    }
  }
}
