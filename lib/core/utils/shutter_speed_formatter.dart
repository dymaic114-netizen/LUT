class ShutterSpeedFormatter {
  static String format(double seconds) {
    if (seconds <= 0) return '0';

    if (seconds < 1) {
      final denominator = (1 / seconds).round();
      if ((1 / denominator - seconds).abs() < 0.001) {
        return '1/$denominator';
      }
    }

    if (seconds == seconds.roundToDouble()) {
      return seconds.round().toString();
    }
    return seconds.toString();
  }
}
