import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/repositories/exif_repository.dart';
import 'package:flutter/services.dart';
import 'package:native_exif/native_exif.dart';

const _standardShutterStops = [
  1, 2, 3, 4, 5, 6, 8, 10, 13, 15, 20, 25, 30, 50, 60, 80, 100, 125, 160,
  200, 250, 320, 400, 500, 800, 1000, 2000, 4000,
];

class ExifRepositoryImpl implements ExifRepository {
  static const _channel = MethodChannel('exif_bridge');

  @override
  Future<CameraParams> parseExif(String filePath) async {
    try {
      final exif = await Exif.fromPath(filePath);
      final tags = await exif.getAttributes();
      final attrs = <String, String?>{};
      if (tags != null) {
        for (final key in tags.keys) {
          attrs[key] = tags[key]?.toString();
        }
      }
      await exif.close();
      return _mapToCameraParams(attrs);
    } catch (_) {
      final ext = filePath.substring(filePath.lastIndexOf('.')).toLowerCase();
      if (ext == '.jpg' || ext == '.jpeg' || ext == '.tiff' || ext == '.tif') {
        try {
          final result = await _channel.invokeMethod<Map>('readExif', {
            'path': filePath,
          });
          if (result != null) {
            final attrs = <String, String?>{};
            for (final entry in result.entries) {
              attrs[entry.key.toString()] = entry.value?.toString();
            }
            return _mapToCameraParams(attrs);
          }
        } catch (_) {}
      }
      return const CameraParams();
    }
  }

  CameraParams _mapToCameraParams(Map<String, String?> attrs) {
    int? iso;
    if (attrs['ISO'] != null) {
      iso = int.tryParse(attrs['ISO']!);
    }

    String? shutterSpeed;
    if (attrs['ExposureTime'] != null) {
      final seconds = num.tryParse(attrs['ExposureTime']!);
      if (seconds != null) {
        shutterSpeed = _formatShutterSpeed(seconds);
      }
    }

    String? aperture;
    if (attrs['FNumber'] != null) {
      final fNum = num.tryParse(attrs['FNumber']!);
      if (fNum != null) {
        aperture = 'f/$fNum';
      }
    }

    String? focalLength;
    if (attrs['FocalLengthIn35mmFilm'] != null) {
      final val = num.tryParse(attrs['FocalLengthIn35mmFilm']!);
      if (val != null) {
        focalLength = '${val}mm';
      }
    } else if (attrs['FocalLength'] != null) {
      final val = num.tryParse(attrs['FocalLength']!);
      if (val != null) {
        focalLength = '${val}mm';
      }
    }

    int? whiteBalance;
    if (attrs['WhiteBalance'] != null) {
      final wbVal = attrs['WhiteBalance']!.trim();
      if (wbVal == '1') {
        whiteBalance = 1;
        if (attrs['ColorTemperature'] != null) {
          whiteBalance = int.tryParse(attrs['ColorTemperature']!) ?? 1;
        }
      }
    }

    String? exposureComp;
    if (attrs['ExposureBiasValue'] != null) {
      exposureComp = attrs['ExposureBiasValue'];
    }

    final String? deviceModel = attrs['Model'];

    return CameraParams(
      iso: iso,
      shutterSpeed: shutterSpeed,
      aperture: aperture,
      focalLength: focalLength,
      whiteBalance: whiteBalance,
      exposureComp: exposureComp,
      deviceModel: deviceModel,
    );
  }

  String _formatShutterSpeed(num seconds) {
    if (seconds >= 1) {
      final rounded = seconds.round();
      return rounded == seconds
          ? '${seconds.toInt()}"'
          : '${seconds.toStringAsFixed(1)}"';
    }

    final denom = (1 / seconds).round();
    for (final stop in _standardShutterStops) {
      if ((denom - stop).abs() <= stop * 0.05) {
        return '1/$stop"';
      }
    }
    return '${seconds.toStringAsFixed(1)}"';
  }
}
