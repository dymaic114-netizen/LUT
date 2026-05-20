import 'dart:math' as math;

import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/repositories/exif_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:native_exif/native_exif.dart';

const _standardShutterStops = [
  1, 2, 3, 4, 5, 6, 8, 10, 13, 15, 20, 25, 30, 50, 60, 80, 100, 125, 160,
  200, 250, 320, 400, 500, 800, 1000, 2000, 4000,
];

class ExifRepositoryImpl implements ExifRepository {
  static const _channel = MethodChannel('exif_bridge');

  static const _keyAliases = <String, String>{
    'ISOSpeedRatings': 'ISO',
    'Iso': 'ISO',
    'ExposureTime': 'ExposureTime',
    'FNumber': 'FNumber',
    'FocalLength': 'FocalLength',
    'FocalLengthIn35mmFilm': 'FocalLengthIn35mmFilm',
    'Model': 'Model',
    'WhiteBalance': 'WhiteBalance',
    'ExposureBiasValue': 'ExposureBiasValue',
    'ColorTemperature': 'ColorTemperature',
  };

  @override
  Future<CameraParams> parseExif(String filePath) async {
    // Primary: MethodChannel ExifInterface (covers more tags)
    final ext = filePath.substring(filePath.lastIndexOf('.')).toLowerCase();
    if (ext == '.jpg' || ext == '.jpeg' || ext == '.tiff' || ext == '.tif' || ext == '.heic' || ext == '.heif') {
      try {
        final result = await _channel.invokeMethod<Map>('readExif', {'path': filePath});
        if (result != null) {
          final attrs = <String, String?>{};
          for (final entry in result.entries) {
            attrs[entry.key.toString()] = entry.value?.toString();
          }
          debugPrint('EXIF ExifInterface attrs: $attrs');
          final params = _mapToCameraParams(attrs);
          if (params.iso != null || params.shutterSpeed != null || params.aperture != null) {
            return params;
          }
        }
      } catch (e) {
        debugPrint('EXIF ExifInterface failed: $e');
      }
    }

    // Fallback: native_exif
    try {
      final exif = await Exif.fromPath(filePath);
      final tags = await exif.getAttributes();
      await exif.close();

      if (tags != null && tags.isNotEmpty) {
        final attrs = _normalizeKeys(tags);
        debugPrint('EXIF native_exif attrs: $attrs');
        final params = _mapToCameraParams(attrs);
        if (params.iso != null || params.shutterSpeed != null || params.aperture != null) {
          return params;
        }
      }
    } catch (e) {
      debugPrint('EXIF native_exif failed: $e');
    }

    return const CameraParams();
  }

  Map<String, String?> _normalizeKeys(Map tags) {
    final result = <String, String?>{};
    for (final key in tags.keys) {
      final strKey = key.toString();
      final value = tags[key]?.toString();
      // Try direct alias match
      final alias = _keyAliases[strKey];
      if (alias != null) {
        result[alias] = value;
      } else {
        // Try case-insensitive suffix match
        for (final entry in _keyAliases.entries) {
          if (strKey.toLowerCase().endsWith(entry.key.toLowerCase())) {
            result[entry.value] = value;
            break;
          }
        }
        // Keep original key too
        if (!result.containsKey(strKey)) {
          result[strKey] = value;
        }
      }
    }
    return result;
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
    } else if (attrs['ApertureValue'] != null) {
      final av = num.tryParse(attrs['ApertureValue']!);
      if (av != null) {
        final fNum = math.pow(2, av / 2);
        aperture = 'f/${fNum.toStringAsFixed(1)}';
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
    // WhiteBalance: 0 = auto, 1 = manual
    // Some devices also store ColorTemperature separately
    if (attrs['WhiteBalance'] != null) {
      final wbVal = attrs['WhiteBalance']!.trim();
      if (wbVal == '1') {
        // Manual white balance - try to get color temperature
        if (attrs['ColorTemperature'] != null) {
          whiteBalance = int.tryParse(attrs['ColorTemperature']!);
        } else {
          whiteBalance = 1; // Manual but no specific temp
        }
      }
      // For auto WB (0), we leave whiteBalance as null
    }
    // Some devices store ColorTemperature directly regardless of WB mode
    if (whiteBalance == null && attrs['ColorTemperature'] != null) {
      final temp = int.tryParse(attrs['ColorTemperature']!);
      if (temp != null && temp > 1000 && temp < 15000) {
        whiteBalance = temp;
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
