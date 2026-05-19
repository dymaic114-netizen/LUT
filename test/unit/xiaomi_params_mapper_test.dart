import 'package:camera_param_carrier/domain/models/xiaomi_preset.dart';
import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nanosecondsToShutterDisplay', () {
    test('5000000 → "1/200"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(5000000), '1/200');
    });

    test('10000000 → "1/100"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(10000000), '1/100');
    });

    test('40000000 → "1/25"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(40000000), '1/25');
    });

    test('500000000 → "1/2"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(500000000), '1/2');
    });

    test('1000000000 → "1"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(1000000000), '1');
    });

    test('2000000000 → "2"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(2000000000), '2');
    });

    test('30000000000 → "30"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(30000000000), '30');
    });

    test('0 → "Auto"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(0), 'Auto');
    });

    test('负数 → "Auto"', () {
      expect(XiaomiParamsMapper.nanosecondsToShutterDisplay(-1), 'Auto');
    });
  });

  group('shutterToNanoseconds', () {
    test('"1/125" → 8000000', () {
      expect(XiaomiParamsMapper.shutterToNanoseconds('1/125'), 8000000);
    });

    test('"1/500" → 2000000', () {
      expect(XiaomiParamsMapper.shutterToNanoseconds('1/500'), 2000000);
    });

    test('"2" → 2000000000', () {
      expect(XiaomiParamsMapper.shutterToNanoseconds('2'), 2000000000);
    });

    test('"1/60" → 16666667 (近似值)', () {
      expect(XiaomiParamsMapper.shutterToNanoseconds('1/60'), 16666667);
    });

    test('"Auto" → null', () {
      expect(XiaomiParamsMapper.shutterToNanoseconds('Auto'), isNull);
    });

    test('空字符串 → null', () {
      expect(XiaomiParamsMapper.shutterToNanoseconds(''), isNull);
    });

    test('"2\"" → 2000000000 (清理秒符号)', () {
      expect(XiaomiParamsMapper.shutterToNanoseconds('2"'), 2000000000);
    });
  });

  group('toXiaomiParams', () {
    test('iso=1600 → map 包含 iso key 且值为 "1600"', () {
      const params = CameraParams(iso: 1600);
      final map = XiaomiParamsMapper.toXiaomiParams(params);
      expect(map[XiaomiParamKeys.iso], '1600');
    });

    test('aperture="f/1.8" → map 包含 aperture key 且值为 "1.8"', () {
      const params = CameraParams(aperture: 'f/1.8');
      final map = XiaomiParamsMapper.toXiaomiParams(params);
      expect(map[XiaomiParamKeys.aperture], '1.8');
    });

    test('exposureComp="+0.7" → map 包含 exposure value key 且值为 "0.7"', () {
      const params = CameraParams(exposureComp: '+0.7');
      final map = XiaomiParamsMapper.toXiaomiParams(params);
      expect(map[XiaomiParamKeys.exposureValue], '0.7');
    });

    test('whiteBalance=3500 → map 包含 whitebalance key 且值为 "3500"', () {
      const params = CameraParams(whiteBalance: 3500);
      final map = XiaomiParamsMapper.toXiaomiParams(params);
      expect(map[XiaomiParamKeys.whiteBalance], '3500');
    });

    test('所有字段为 null → 返回空 map', () {
      const params = CameraParams();
      final map = XiaomiParamsMapper.toXiaomiParams(params);
      expect(map, isEmpty);
    });
  });

  group('toXiaomiParams 边界', () {
    test('曝光补偿 "-0.7" → 值为 "-0.7"（保留负号）', () {
      const params = CameraParams(exposureComp: '-0.7');
      final map = XiaomiParamsMapper.toXiaomiParams(params);
      expect(map[XiaomiParamKeys.exposureValue], '-0.7');
    });

    test('曝光补偿 "0" → 值为 "0"', () {
      const params = CameraParams(exposureComp: '0');
      final map = XiaomiParamsMapper.toXiaomiParams(params);
      expect(map[XiaomiParamKeys.exposureValue], '0.0');
    });
  });
}
