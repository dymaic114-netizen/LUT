import 'package:flutter/foundation.dart';

class CrashlyticsHelper {
  CrashlyticsHelper._();

  static void recordError(Object error, StackTrace stack, {String? reason}) {
    // TODO: Firebase 接入后改为 FirebaseCrashlytics.instance.recordError
    if (kReleaseMode) {
      debugPrint('[$reason] $error');
      debugPrint('Stack: $stack');
    } else {
      debugPrint('[$reason] $error');
    }
  }

  static void log(String message) {
    if (kReleaseMode) {
      debugPrint('CrashlyticsLog: $message');
    } else {
      debugPrint('CrashlyticsLog: $message');
    }
  }
}
