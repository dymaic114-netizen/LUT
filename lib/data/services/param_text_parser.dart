import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';

/// Result of parsing parameter text
class ParsedParams {
  const ParsedParams({
    this.presetName,
    this.iso,
    this.shutterSpeed,
    this.aperture,
    this.focalLength,
    this.whiteBalance,
    this.exposureComp,
    this.deviceModel,
    this.tone,
    this.colorTemp,
    this.colorTone,
    this.vibrance,
    this.texture,
    this.location,
    this.weather,
    this.lighting,
    this.accessories,
    this.userNotes,
  });

  final String? presetName;
  final int? iso;
  final String? shutterSpeed;
  final String? aperture;
  final String? focalLength;
  final int? whiteBalance;
  final String? exposureComp;
  final String? deviceModel;

  final int? tone;
  final int? colorTemp;
  final int? colorTone;
  final int? vibrance;
  final int? texture;

  // Notes
  final String? location;
  final String? weather;
  final String? lighting;
  final String? accessories;
  final String? userNotes;

  int get fieldCount {
    var count = 0;
    if (presetName != null) count++;
    if (iso != null) count++;
    if (shutterSpeed != null) count++;
    if (aperture != null) count++;
    if (focalLength != null) count++;
    if (whiteBalance != null) count++;
    if (exposureComp != null) count++;
    if (deviceModel != null) count++;
    if (tone != null) count++;
    if (colorTemp != null) count++;
    if (colorTone != null) count++;
    if (vibrance != null) count++;
    if (texture != null) count++;
    if (location != null) count++;
    if (weather != null) count++;
    if (lighting != null) count++;
    if (accessories != null) count++;
    if (userNotes != null) count++;
    return count;
  }

  bool get hasAny => fieldCount > 0;

  CameraParams toCameraParams() => CameraParams(
        iso: iso,
        shutterSpeed: shutterSpeed,
        aperture: aperture,
        focalLength: focalLength,
        whiteBalance: whiteBalance,
        exposureComp: exposureComp,
        deviceModel: deviceModel,
      );

  StyleParams? toStyleParams() {
    if (tone == null &&
        colorTemp == null &&
        colorTone == null &&
        vibrance == null &&
        texture == null) {
      return null;
    }
    return StyleParams(
      tone: tone,
      colorTemp: colorTemp,
      colorTone: colorTone,
      vibrance: vibrance,
      texture: texture,
    );
  }

  PresetNotes? toPresetNotes() {
    if (location == null &&
        weather == null &&
        lighting == null &&
        accessories == null &&
        userNotes == null) {
      return null;
    }
    return PresetNotes(
      location: location,
      weather: weather,
      lighting: lighting,
      accessories: accessories,
      userNotes: userNotes,
    );
  }
}

/// Parse camera parameters from text
class ParamTextParser {
  static ParsedParams parse(String text) {
    if (text.isEmpty) return const ParsedParams();

    // Normalize: collapse spaces (not newlines), strip brackets
    final normalized = text
        .replaceAll(RegExp(r'[【】\[\]「」『』]'), ' ')
        .replaceAll(RegExp(r'[^\S\n]+'), ' ')
        .trim();

    // === Phase 1: keyword-based regexes against full text ===
    int? iso;
    String? shutterSpeed;
    String? aperture;
    String? focalLength;
    int? whiteBalance;
    String? exposureComp;
    String? deviceModel;
    int? tone;
    int? colorTemp;
    int? colorTone;
    int? vibrance;
    int? texture;
    String? location;
    String? weather;
    String? lighting;

    // ISO
    final isoM = RegExp(r'iso[:：\s]*(\d{2,5})', caseSensitive: false)
        .firstMatch(normalized);
    if (isoM != null) iso = int.tryParse(isoM.group(1)!);

    // Shutter Speed (keyword)
    final ssM = RegExp(
      r'(?:快门|ss|shutter|速度|曝光时间)[:：\s]*(\d+(?:\.\d+)?(?:/\d+)?)\s*["s"]?',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (ssM != null) shutterSpeed = formatShutter(ssM.group(1)!);

    // Aperture (keyword)
    final apM = RegExp(r'(?:光圈|aperture)[:：\s]*f/?(\d+\.?\d*)',
            caseSensitive: false)
        .firstMatch(normalized);
    if (apM != null) {
      final val = apM.group(1)!;
      final fNum = double.tryParse(val);
      if (fNum != null && fNum >= 1.0 && fNum <= 32.0) aperture = 'f/$val';
    }

    // Focal Length (keyword, mm optional)
    final flM = RegExp(r'(?:焦距|fl|focal)[:：\s]*(\d+\.?\d*)\s*(?:mm)?',
            caseSensitive: false)
        .firstMatch(normalized);
    if (flM != null) {
      final val = flM.group(1)!;
      final fl = double.tryParse(val);
      if (fl != null && fl >= 1 && fl <= 1200) focalLength = '${val}mm';
    }

    // White Balance (keyword)
    final wbM = RegExp(
      r'(?:白平衡|色温|wb|white\s*balance)[:：\s]*(\d+\.?\d*)\s*[kK]?',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (wbM != null) {
      final temp = int.tryParse(wbM.group(1)!);
      if (temp != null && temp >= 1 && temp <= 15000) whiteBalance = temp;
    }

    // Exposure Compensation
    final evM = RegExp(r'(?:曝光补偿|\bev\b|exposure\s*comp)[:：\s]*([+-]?\d+\.?\d*)',
            caseSensitive: false)
        .firstMatch(normalized);
    if (evM != null) {
      final ev = double.tryParse(evM.group(1)!);
      if (ev != null && ev >= -5.0 && ev <= 5.0) {
        exposureComp =
            ev >= 0 ? '+${ev.toStringAsFixed(1)}' : ev.toStringAsFixed(1);
      }
    }

    // Device Model
    final devM = RegExp(
      r'(iPhone\s*\d+\s*(?:Pro\s*(?:Max)?|Plus|mini)?|Sony\s*\w+|Canon\s*\w+|Nikon\s*\w+|Fuji\s*\w+|华为\s*\w+|小米\s*\w+|OPPO\s*\w+|vivo\s*\w+|Samsung\s*Galaxy\s*\w+)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (devM != null) deviceModel = devM.group(1)!.trim();

    // Style Params
    final toneM = RegExp(r'色调[:：\s]*(-?\d+)').firstMatch(normalized);
    if (toneM != null) tone = int.tryParse(toneM.group(1)!);

    final ctM = RegExp(r'色温偏移[:：\s]*(-?\d+)').firstMatch(normalized);
    if (ctM != null) colorTemp = int.tryParse(ctM.group(1)!);

    final ctoM = RegExp(r'色调风格[:：\s]*(\d+)').firstMatch(normalized);
    if (ctoM != null) colorTone = int.tryParse(ctoM.group(1)!);

    final vibM = RegExp(r'自然饱和度[:：\s]*(-?\d+)').firstMatch(normalized);
    if (vibM != null) vibrance = int.tryParse(vibM.group(1)!);

    final texM = RegExp(r'纹理[:：\s]*(-?\d+)').firstMatch(normalized);
    if (texM != null) texture = int.tryParse(texM.group(1)!);

    // Notes (keyword-based, lazy capture stops at next note keyword/pipe/end)
    final locM = RegExp(
      r'(?:地点|location|拍摄地|地址)[:：\s]+(.+?)(?=\s*[|｜·•]|\s*(?:天气|weather|光线|lighting|光源)|$)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (locM != null) {
      location = locM.group(1)!.trim();
      if (location!.length > 50) location = location!.substring(0, 50);
    }

    final weaM = RegExp(
      r'(?:天气|weather)[:：\s]+(.+?)(?=\s*[|｜·•]|\s*(?:光线|lighting|光源|地点|location)|$)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (weaM != null) {
      weather = weaM.group(1)!.trim();
      if (weather!.length > 30) weather = weather!.substring(0, 30);
    }

    final ligM = RegExp(
      r'(?:光线|lighting|光源)[:：\s]+(.+?)(?=\s*[|｜·•]|\s*(?:地点|location|天气|weather)|$)',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (ligM != null) {
      lighting = ligM.group(1)!.trim();
      if (lighting!.length > 30) lighting = lighting!.substring(0, 30);
    }

    // === Phase 2: bare-value fallback regexes ===

    // Bare aperture: f/X.X without keyword
    if (aperture == null) {
      final bareApM =
          RegExp(r'\bf/(\d+\.?\d*)', caseSensitive: false)
              .firstMatch(normalized);
      if (bareApM != null) {
        final val = bareApM.group(1)!;
        final fNum = double.tryParse(val);
        if (fNum != null && fNum >= 1.0 && fNum <= 32.0) aperture = 'f/$val';
      }
    }

    // Bare focal length: XXmm without keyword
    if (focalLength == null) {
      final bareFlM =
          RegExp(r'\b(\d+)\s*mm\b', caseSensitive: false)
              .firstMatch(normalized);
      if (bareFlM != null) {
        final val = bareFlM.group(1)!;
        final fl = double.tryParse(val);
        if (fl != null && fl >= 1 && fl <= 1200) focalLength = '${val}mm';
      }
    }

    // Bare shutter: 1/NNNs or 1/NNN" without keyword
    if (shutterSpeed == null) {
      final bareSsM =
          RegExp(r'\b(1/\d{1,4})\s*["s]?\b').firstMatch(normalized);
      if (bareSsM != null) shutterSpeed = formatShutter(bareSsM.group(1)!);
    }

    // === Phase 3: preset name from first segment ===
    String? presetName;
    final firstSeg = normalized
        .split(RegExp(r'\n+'))
        .first
        .split(RegExp(r'\s*[|｜·•]\s*'))
        .first
        .trim();
    if (firstSeg.isNotEmpty &&
        !RegExp(r'\d').hasMatch(firstSeg) &&
        !firstSeg.contains(':') &&
        !firstSeg.contains('：') &&
        firstSeg.length <= 30) {
      presetName = firstSeg;
    }

    // === Phase 4: userNotes from unmatched segments ===
    final segments = <String>[];
    for (final line in normalized.split(RegExp(r'\n+'))) {
      segments.addAll(line.split(RegExp(r'\s*[|｜·•]\s*')));
    }

    final keywordHints = [
      'iso', '快门', 'shutter', '光圈', 'aperture', '焦距', 'focal',
      '白平衡', 'wb', '曝光补偿', 'ev', '色调', '色温偏移', '色调风格',
      '自然饱和度', '纹理', '地点', 'location', '天气', 'weather',
      '光线', 'lighting', 'iPhone', 'Sony', 'Canon', 'Nikon', 'Fuji',
      '华为', '小米', 'OPPO', 'vivo', 'Samsung',
    ];

    String? userNotes;
    final unmatched = <String>[];
    for (final seg in segments) {
      final trimmed = seg.trim();
      if (trimmed.isEmpty || trimmed == presetName) continue;

      final hasKeyword = keywordHints.any(
          (k) => trimmed.toLowerCase().contains(k.toLowerCase()));
      final hasBareValue = RegExp(r'\bf/\d+').hasMatch(trimmed) ||
          RegExp(r'\d+mm').hasMatch(trimmed);
      if (!hasKeyword && !hasBareValue) {
        unmatched.add(trimmed);
      }
    }

    if (unmatched.isNotEmpty) {
      userNotes = unmatched.join(' | ');
      if (userNotes!.length > 500) userNotes = userNotes!.substring(0, 500);
    }

    return ParsedParams(
      presetName: presetName,
      iso: iso,
      shutterSpeed: shutterSpeed,
      aperture: aperture,
      focalLength: focalLength,
      whiteBalance: whiteBalance,
      exposureComp: exposureComp,
      deviceModel: deviceModel,
      tone: tone,
      colorTemp: colorTemp,
      colorTone: colorTone,
      vibrance: vibrance,
      texture: texture,
      location: location,
      weather: weather,
      lighting: lighting,
      accessories: null,
      userNotes: userNotes,
    );
  }

  static String formatShutter(String val) {
    if (val.contains('/')) {
      final parts = val.split('/');
      if (parts.length != 2) return '$val"';
      final num = int.tryParse(parts[0]);
      final denom = int.tryParse(parts[1]);
      if (num == null || denom == null || denom == 0) return '$val"';
      if (num == 1) return '1/$denom"';
      final seconds = num / denom;
      return seconds >= 1 ? '${seconds.toStringAsFixed(1)}"' : '1/$denom"';
    }
    final seconds = double.tryParse(val);
    if (seconds != null) {
      if (seconds >= 1) {
        return seconds == seconds.roundToDouble()
            ? '${seconds.toInt()}"'
            : '${seconds.toStringAsFixed(1)}"';
      }
      final denom = (1 / seconds).round();
      if (denom <= 8000 && denom >= 1) {
        return '1/$denom"';
      }
    }
    return '$val"';
  }
}
