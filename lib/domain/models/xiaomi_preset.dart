import 'package:camera_param_carrier/domain/models/camera_params.dart';

enum XiaomiPresetType {
  style,
  manual,
}

class XiaomiParamKeys {
  const XiaomiParamKeys._();

  static const iso = 'p_pref_qc_camera_iso_key';
  static const exposureTime = 'p_pref_qc_camera_exposuretime_key';
  static const aperture = 'p_pref_camera_pro_aperture_key';
  static const exposureValue = 'p_pref_qc_camera_pro_exposure_value_key';
  static const whiteBalance = 'p_pref_camera_whitebalance_key_new';
  static const focusPosition = 'p_pref_focus_position_key';
  static const autoExposure = 'p_pref_camera_autoexposure_key';
  static const cvType = 'p_pref_camera_cv_type_key';
  static const lensType = 'p_pref_camera_manually_lens_';
  static const zoomRetain = 'p_pref_camera_zoom_retain_key';

  static const tone = 'p_pref_qc_camera_style_tone_key';
  static const colorTemp = 'p_pref_qc_camera_style_color_temp_key';
  static const colorTone = 'p_pref_qc_camera_style_color_tone_key';
  static const vibrance = 'p_pref_qc_camera_style_vibrance_key';
  static const texture = 'p_pref_qc_camera_style_texture_key';
}

enum XiaomiPrefKey {
  iso('qc_camera_iso_key'),
  exposureTime('qc_camera_exposuretime_key'),
  aperture('camera_pro_aperture_key'),
  exposureValue('qc_camera_pro_exposure_value_key'),
  whiteBalance('camera_whitebalance_key_new'),
  focusPosition('focus_position_key'),
  autoExposure('camera_autoexposure_key'),
  cvType('camera_cv_type_key'),
  lensType('camera_manually_lens'),
  zoomRetain('camera_zoom_retain_key'),
  tone('qc_camera_style_tone_key'),
  colorTemp('qc_camera_style_color_temp_key'),
  colorTone('qc_camera_style_color_tone_key'),
  vibrance('qc_camera_style_vibrance_key'),
  texture('qc_camera_style_texture_key');

  const XiaomiPrefKey(this.suffix);

  final String suffix;

  static const _prefix = 'p_pref_';

  static XiaomiPrefKey? fromFileName(String fileName) {
    if (!fileName.startsWith(_prefix)) return null;
    final stripped = fileName.substring(_prefix.length);

    // lensType suffix has trailing underscore, value may contain underscores
    if (stripped.startsWith('${XiaomiPrefKey.lensType.suffix}_')) {
      return XiaomiPrefKey.lensType;
    }

    final lastUnderscore = stripped.lastIndexOf('_');
    if (lastUnderscore == -1) return null;
    final keySuffix = stripped.substring(0, lastUnderscore);
    for (final key in XiaomiPrefKey.values) {
      if (key.suffix == keySuffix) return key;
    }
    return null;
  }

  static String? extractValue(String fileName) {
    if (!fileName.startsWith(_prefix)) return null;
    final stripped = fileName.substring(_prefix.length);

    if (stripped.startsWith('${XiaomiPrefKey.lensType.suffix}_')) {
      return stripped.substring(XiaomiPrefKey.lensType.suffix.length + 1);
    }

    final lastUnderscore = stripped.lastIndexOf('_');
    if (lastUnderscore == -1) return null;
    return stripped.substring(lastUnderscore + 1);
  }

  String toFileName(String value) => '$_prefix${suffix}_$value';

  bool get isStyleKey => switch (this) {
        XiaomiPrefKey.tone ||
        XiaomiPrefKey.colorTemp ||
        XiaomiPrefKey.colorTone ||
        XiaomiPrefKey.vibrance ||
        XiaomiPrefKey.texture =>
          true,
        _ => false,
      };

  bool get isCameraKey => !isStyleKey;
}

class XiaomiPresetData {
  const XiaomiPresetData({
    required this.type,
    required this.author,
    required this.displayName,
    required this.timestamp,
    this.iso,
    this.exposureTimeNs,
    this.aperture,
    this.exposureValue,
    this.whiteBalance,
    this.focusPosition,
    this.autoExposure,
    this.cvType,
    this.lensType,
    this.zoomRetain,
    this.tone,
    this.colorTemp,
    this.colorTone,
    this.vibrance,
    this.texture,
  });

  final XiaomiPresetType type;
  final String author;
  final String displayName;
  final int timestamp;

  final int? iso;
  final int? exposureTimeNs;
  final double? aperture;
  final double? exposureValue;
  final int? whiteBalance;
  final int? focusPosition;
  final bool? autoExposure;
  final int? cvType;
  final String? lensType;
  final double? zoomRetain;

  final int? tone;
  final int? colorTemp;
  final int? colorTone;
  final int? vibrance;
  final int? texture;

  static XiaomiPresetData? parseZipFileName(String zipFileName) {
    final name = zipFileName.replaceAll('.zip', '');
    final firstUnderscore = name.indexOf('_');
    if (firstUnderscore == -1) return null;

    final typeStr = name.substring(0, firstUnderscore);
    final rest = name.substring(firstUnderscore + 1);

    final type = switch (typeStr) {
      'Style' => XiaomiPresetType.style,
      'Manual' => XiaomiPresetType.manual,
      _ => null,
    };
    if (type == null) return null;

    final parts = rest.split('_');
    if (parts.length < 2) return null;

    final author = parts[0];
    final timestamp = int.tryParse(parts[1]) ?? 0;
    final displayName = parts.length > 2 ? parts.sublist(2).join('_') : '';

    return XiaomiPresetData(
      type: type,
      author: author,
      displayName: displayName,
      timestamp: timestamp,
    );
  }
}

class XiaomiPresetDataBuilder {
  XiaomiPresetType? type;
  String author = '';
  String displayName = '';
  int timestamp = 0;

  int? iso;
  int? exposureTimeNs;
  double? aperture;
  double? exposureValue;
  int? whiteBalance;
  int? focusPosition;
  bool? autoExposure;
  int? cvType;
  String? lensType;
  double? zoomRetain;

  int? tone;
  int? colorTemp;
  int? colorTone;
  int? vibrance;
  int? texture;

  void applyEntry(String fileName) {
    final key = XiaomiPrefKey.fromFileName(fileName);
    final value = XiaomiPrefKey.extractValue(fileName);
    if (key == null || value == null) return;

    switch (key) {
      case XiaomiPrefKey.iso:
        iso = int.tryParse(value);
      case XiaomiPrefKey.exposureTime:
        exposureTimeNs = int.tryParse(value);
      case XiaomiPrefKey.aperture:
        aperture = double.tryParse(value);
      case XiaomiPrefKey.exposureValue:
        exposureValue = double.tryParse(value);
      case XiaomiPrefKey.whiteBalance:
        whiteBalance = int.tryParse(value);
      case XiaomiPrefKey.focusPosition:
        focusPosition = int.tryParse(value);
      case XiaomiPrefKey.autoExposure:
        final parsed = int.tryParse(value);
        if (parsed != null) autoExposure = parsed != 0;
      case XiaomiPrefKey.cvType:
        cvType = int.tryParse(value);
      case XiaomiPrefKey.lensType:
        lensType = value;
      case XiaomiPrefKey.zoomRetain:
        zoomRetain = double.tryParse(value);
      case XiaomiPrefKey.tone:
        tone = int.tryParse(value);
      case XiaomiPrefKey.colorTemp:
        colorTemp = int.tryParse(value);
      case XiaomiPrefKey.colorTone:
        colorTone = int.tryParse(value);
      case XiaomiPrefKey.vibrance:
        vibrance = int.tryParse(value);
      case XiaomiPrefKey.texture:
        texture = int.tryParse(value);
    }
  }

  void applyZipFileName(String zipFileName) {
    final data = XiaomiPresetData.parseZipFileName(zipFileName);
    if (data == null) return;
    type = data.type;
    author = data.author;
    displayName = data.displayName;
    timestamp = data.timestamp;
  }

  XiaomiPresetData? build() {
    if (type == null) return null;
    return XiaomiPresetData(
      type: type!,
      author: author,
      displayName: displayName,
      timestamp: timestamp,
      iso: iso,
      exposureTimeNs: exposureTimeNs,
      aperture: aperture,
      exposureValue: exposureValue,
      whiteBalance: whiteBalance,
      focusPosition: focusPosition,
      autoExposure: autoExposure,
      cvType: cvType,
      lensType: lensType,
      zoomRetain: zoomRetain,
      tone: tone,
      colorTemp: colorTemp,
      colorTone: colorTone,
      vibrance: vibrance,
      texture: texture,
    );
  }
}

class XiaomiParamsMapper {
  const XiaomiParamsMapper._();

  static const _standardDenominators = [
    1, 2, 3, 4, 5, 6, 8, 10, 13, 15, 20, 25, 30, 50, 60, 80, 100, 125, 160,
    200, 250, 320, 400, 500, 800, 1000, 2000, 4000
  ];

  static Map<String, String> toXiaomiParams(CameraParams params) {
    final map = <String, String>{};
    if (params.iso != null) {
      map[XiaomiParamKeys.iso] = params.iso.toString();
    }
    if (params.shutterSpeed != null) {
      final ns = shutterToNanoseconds(params.shutterSpeed!);
      if (ns != null) {
        map[XiaomiParamKeys.exposureTime] = ns.toString();
      }
    }
    if (params.aperture != null) {
      final parsed = _parseApertureToXiaomi(params.aperture!);
      if (parsed != null) {
        map[XiaomiParamKeys.aperture] = parsed;
      }
    }
    if (params.exposureComp != null) {
      final parsed = _parseExposureCompToXiaomi(params.exposureComp!);
      if (parsed != null) {
        map[XiaomiParamKeys.exposureValue] = parsed;
      }
    }
    if (params.whiteBalance != null) {
      map[XiaomiParamKeys.whiteBalance] = params.whiteBalance.toString();
    }
    return map;
  }

  static CameraParams fromXiaomiParams(Map<String, String> params) {
    return CameraParams(
      iso: _parseIntOrNull(params[XiaomiParamKeys.iso]),
      shutterSpeed: params.containsKey(XiaomiParamKeys.exposureTime)
          ? nanosecondsToShutterDisplay(
              int.tryParse(params[XiaomiParamKeys.exposureTime]!) ?? 0)
          : null,
      aperture: params.containsKey(XiaomiParamKeys.aperture)
          ? _parseApertureFromXiaomi(params[XiaomiParamKeys.aperture]!)
          : null,
      exposureComp: params.containsKey(XiaomiParamKeys.exposureValue)
          ? _parseExposureCompFromXiaomi(params[XiaomiParamKeys.exposureValue]!)
          : null,
      whiteBalance: _parseIntOrNull(params[XiaomiParamKeys.whiteBalance]),
    );
  }

  static String nanosecondsToShutterDisplay(int nanoseconds) {
    if (nanoseconds <= 0) return 'Auto';
    final seconds = nanoseconds / 1000000000;
    if (seconds >= 1) {
      return seconds == seconds.roundToDouble()
          ? '${seconds.round()}'
          : seconds.toStringAsFixed(1);
    }
    final rawDenom = 1 / seconds;
    final match = _standardDenominators
        .where((d) => (d - rawDenom).abs() / d < 0.05)
        .firstOrNull;
    if (match != null) return '1/$match';
    return seconds.toStringAsFixed(1);
  }

  static int? shutterToNanoseconds(String display) {
    if (display.isEmpty || display == 'Auto') return null;
    final cleaned = display.replaceAll('"', '').replaceAll('″', '');
    if (cleaned.contains('/')) {
      final parts = cleaned.split('/');
      final numerator = double.tryParse(parts[0]) ?? 1;
      final denominator = double.tryParse(parts[1]) ?? 1;
      if (denominator == 0) return null;
      return (numerator / denominator * 1000000000).round();
    }
    final seconds = double.tryParse(cleaned);
    if (seconds == null) return null;
    return (seconds * 1000000000).round();
  }

  static String? _parseApertureToXiaomi(String display) {
    final stripped = display.replaceFirst(RegExp(r'^f/'), '');
    final value = double.tryParse(stripped);
    if (value == null) return null;
    return value.toStringAsFixed(1);
  }

  static String? _parseApertureFromXiaomi(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return null;
    return 'f/${parsed.toStringAsFixed(1)}';
  }

  static String? _parseExposureCompToXiaomi(String display) {
    final stripped = display.replaceFirst('+', '');
    final value = double.tryParse(stripped);
    if (value == null) return null;
    return value.toStringAsFixed(1);
  }

  static String? _parseExposureCompFromXiaomi(String value) {
    final parsed = double.tryParse(value);
    if (parsed == null) return null;
    final text = parsed.toStringAsFixed(1);
    if (parsed > 0) return '+$text';
    return text;
  }

  static int? _parseIntOrNull(String? value) {
    if (value == null) return null;
    return int.tryParse(value);
  }
}

class XiaomiPresetBuilder {
  const XiaomiPresetBuilder._();

  static String buildZipFileName(
    XiaomiPresetType type,
    String author,
    int timestamp,
    String displayName,
  ) {
    final typePrefix = switch (type) {
      XiaomiPresetType.style => 'Style',
      XiaomiPresetType.manual => 'Manual',
    };
    return '${typePrefix}_${author}_${timestamp}_$displayName.zip';
  }

  static List<String> buildFileEntries(XiaomiPresetData data) {
    final entries = <String>[];

    entries.add('t');
    entries.add('ac');
    entries.add(switch (data.type) {
      XiaomiPresetType.style => 'v_2',
      XiaomiPresetType.manual => 'v_3',
    });

    if (data.iso != null && data.iso! > 0) {
      entries.add(XiaomiPrefKey.iso.toFileName('${data.iso}'));
    }
    if (data.exposureTimeNs != null && data.exposureTimeNs! > 0) {
      entries.add(
          XiaomiPrefKey.exposureTime.toFileName('${data.exposureTimeNs}'));
    }
    if (data.aperture != null && data.aperture! > 0) {
      entries.add(XiaomiPrefKey.aperture
          .toFileName(data.aperture!.toStringAsFixed(1)));
    }
    if (data.exposureValue != null && data.exposureValue != 0) {
      entries.add(XiaomiPrefKey.exposureValue
          .toFileName(data.exposureValue!.toStringAsFixed(1)));
    }
    if (data.whiteBalance != null && data.whiteBalance! > 0) {
      entries.add(XiaomiPrefKey.whiteBalance.toFileName('${data.whiteBalance}'));
    }
    if (data.focusPosition != null) {
      entries.add(
          XiaomiPrefKey.focusPosition.toFileName('${data.focusPosition}'));
    }
    if (data.autoExposure != null) {
      entries.add(XiaomiPrefKey.autoExposure
          .toFileName(data.autoExposure! ? '1' : '0'));
    }
    if (data.cvType != null) {
      entries.add(XiaomiPrefKey.cvType.toFileName('${data.cvType}'));
    }
    if (data.lensType != null && data.lensType!.isNotEmpty) {
      entries.add(XiaomiPrefKey.lensType.toFileName(data.lensType!));
    }
    if (data.zoomRetain != null && data.zoomRetain! > 0) {
      entries.add(XiaomiPrefKey.zoomRetain
          .toFileName(data.zoomRetain!.toStringAsFixed(1)));
    }

    if (data.tone != null) {
      entries.add(XiaomiPrefKey.tone.toFileName('${data.tone}'));
    }
    if (data.colorTemp != null) {
      entries.add(XiaomiPrefKey.colorTemp.toFileName('${data.colorTemp}'));
    }
    if (data.colorTone != null) {
      entries.add(XiaomiPrefKey.colorTone.toFileName('${data.colorTone}'));
    }
    if (data.vibrance != null) {
      entries.add(XiaomiPrefKey.vibrance.toFileName('${data.vibrance}'));
    }
    if (data.texture != null) {
      entries.add(XiaomiPrefKey.texture.toFileName('${data.texture}'));
    }

    return entries;
  }
}
