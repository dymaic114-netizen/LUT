import 'package:camera_param_carrier/core/utils/pixel_ratio_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calculatePixelRatio', () {
    test('contentHeight=1000 → ratio=3.0', () {
      final ratio = calculatePixelRatio(1000);
      expect(ratio, 3.0);
    });

    test('contentHeight=2000 → ratio=2.5', () {
      final ratio = calculatePixelRatio(2000);
      const expected = 4096 / 2000;
      expect(ratio, closeTo(expected, 0.01));
    });

    test('contentHeight=3000 → ratio=2.0', () {
      final ratio = calculatePixelRatio(3000);
      const expected = 4096 / 3000;
      expect(ratio, closeTo(expected, 0.01));
    });
  });
}
