import 'package:camera_param_carrier/core/utils/shutter_speed_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShutterSpeedFormatter', () {
    test('0.002 → "1/500"', () {
      expect(ShutterSpeedFormatter.format(0.002), '1/500');
    });

    test('0.125 → "1/8"', () {
      expect(ShutterSpeedFormatter.format(0.125), '1/8');
    });

    test('0.7 → "0.7"', () {
      expect(ShutterSpeedFormatter.format(0.7), '0.7');
    });

    test('2.0 → "2"', () {
      expect(ShutterSpeedFormatter.format(2.0), '2');
    });

    test('30.0 → "30"', () {
      expect(ShutterSpeedFormatter.format(30.0), '30');
    });
  });
}
