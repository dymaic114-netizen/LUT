import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsHelper {
  CrashlyticsHelper._();

  static void recordError(Object error, StackTrace stack, {String? reason}) {
    if (kReleaseMode) {
      try {
        final crashlytics = FirebaseCrashlytics.instance;
        if (reason != null) {
          crashlytics.log(reason);
        }
        crashlytics.recordError(error, stack);
      } catch (_) {
        debugPrint('CrashlyticsHelper: $error');
      }
    } else {
      debugPrint('[$reason] $error');
    }
  }

  static void log(String message) {
    if (kReleaseMode) {
      try {
        FirebaseCrashlytics.instance.log(message);
      } catch (_) {}
    }
  }
}
