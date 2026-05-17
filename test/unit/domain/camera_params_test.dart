import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CameraParams', () {
    test('toMap/fromMap 往返一致性', () {
      const params = CameraParams(
        iso: 400,
        shutterSpeed: '1/250',
        aperture: '2.8',
        focalLength: '85mm',
        whiteBalance: 5600,
        exposureComp: '+0.3',
        focusMode: 'AF-C',
        deviceModel: 'Sony A7M4',
      );

      final map = params.toMap();
      final restored = CameraParams.fromMap(map);

      expect(restored?.iso, params.iso);
      expect(restored?.shutterSpeed, params.shutterSpeed);
      expect(restored?.aperture, params.aperture);
      expect(restored?.focalLength, params.focalLength);
      expect(restored?.whiteBalance, params.whiteBalance);
      expect(restored?.exposureComp, params.exposureComp);
      expect(restored?.focusMode, params.focusMode);
      expect(restored?.deviceModel, params.deviceModel);
    });

    test('copyWith 只修改指定字段，其他不变', () {
      const params = CameraParams(
        iso: 400,
        shutterSpeed: '1/250',
        aperture: '2.8',
      );

      final updated = params.copyWith(iso: 800);

      expect(updated.iso, 800);
      expect(updated.shutterSpeed, '1/250');
      expect(updated.aperture, '2.8');
    });

    test('copyWith 参数为 null 时字段变为 null', () {
      const params = CameraParams(
        iso: 400,
        shutterSpeed: '1/250',
      );

      final updated = params.copyWith(iso: null);

      expect(updated.iso, isNull);
      expect(updated.shutterSpeed, '1/250');
    });
  });
}
