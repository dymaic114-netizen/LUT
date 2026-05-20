import 'package:camera_param_carrier/data/services/param_text_parser.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class _FieldPattern {
  _FieldPattern({required this.keyword, required this.value});
  final RegExp keyword;
  final RegExp value;
}

/// Parse camera parameters from OCR recognized text.
/// Uses OCR structure + keyword positioning + regex.
class OcrParamParser {
  static ParsedParams parse(RecognizedText recognizedText) {
    final fullText = recognizedText.text;
    if (fullText.isEmpty) return const ParsedParams();

    // Normalize brackets and extra spaces per line
    final lines = <_OcrLine>[];
    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        final normalized = line.text
            .replaceAll(RegExp(r'[【】\[\]「」『』]'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        if (normalized.isNotEmpty) {
          lines.add(_OcrLine(normalized, line));
        }
      }
    }

    if (lines.isEmpty) return const ParsedParams();

    final fullNormalized = fullText
        .replaceAll(RegExp(r'[【】\[\]「」『』]'), ' ')
        .replaceAll(RegExp(r'[^\S\n]+'), ' ')
        .trim();

    // === Phase 1: Per-line keyword positioning + value extraction ===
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

    final matchedFields = <String>{};

    for (final line in lines) {
      _tryMatchField(line.text, 'iso', _patterns['iso']!, matchedFields, (v) {
        iso = int.tryParse(v);
        if (iso == null) matchedFields.remove('iso');
      });

      _tryMatchField(line.text, 'shutterSpeed', _patterns['shutterSpeed']!, matchedFields, (v) {
        shutterSpeed = ParamTextParser.formatShutter(v);
        if (shutterSpeed == null) matchedFields.remove('shutterSpeed');
      });

      _tryMatchField(line.text, 'aperture', _patterns['aperture']!, matchedFields, (v) {
        final fNum = double.tryParse(v);
        if (fNum != null && fNum >= 1.0 && fNum <= 32.0) {
          aperture = 'f/$v';
        } else {
          matchedFields.remove('aperture');
        }
      });

      _tryMatchField(line.text, 'focalLength', _patterns['focalLength']!, matchedFields, (v) {
        final fl = double.tryParse(v);
        if (fl != null && fl >= 1 && fl <= 1200) {
          focalLength = '${v}mm';
        } else {
          matchedFields.remove('focalLength');
        }
      });

      _tryMatchField(line.text, 'whiteBalance', _patterns['whiteBalance']!, matchedFields, (v) {
        final temp = int.tryParse(v);
        if (temp != null && temp >= 1 && temp <= 15000) {
          whiteBalance = temp;
        } else {
          matchedFields.remove('whiteBalance');
        }
      });

      _tryMatchField(line.text, 'exposureComp', _patterns['exposureComp']!, matchedFields, (v) {
        final ev = double.tryParse(v);
        if (ev != null && ev >= -5.0 && ev <= 5.0) {
          exposureComp = ev >= 0 ? '+${ev.toStringAsFixed(1)}' : ev.toStringAsFixed(1);
        } else {
          matchedFields.remove('exposureComp');
        }
      });

      _tryMatchField(line.text, 'tone', _patterns['tone']!, matchedFields, (v) {
        tone = int.tryParse(v);
        if (tone == null) matchedFields.remove('tone');
      });

      _tryMatchField(line.text, 'colorTemp', _patterns['colorTemp']!, matchedFields, (v) {
        colorTemp = int.tryParse(v);
        if (colorTemp == null) matchedFields.remove('colorTemp');
      });

      _tryMatchField(line.text, 'colorTone', _patterns['colorTone']!, matchedFields, (v) {
        colorTone = int.tryParse(v);
        if (colorTone == null) matchedFields.remove('colorTone');
      });

      _tryMatchField(line.text, 'vibrance', _patterns['vibrance']!, matchedFields, (v) {
        vibrance = int.tryParse(v);
        if (vibrance == null) matchedFields.remove('vibrance');
      });

      _tryMatchField(line.text, 'texture', _patterns['texture']!, matchedFields, (v) {
        texture = int.tryParse(v);
        if (texture == null) matchedFields.remove('texture');
      });

      _tryMatchField(line.text, 'location', _patterns['location']!, matchedFields, (v) {
        location = v.length > 50 ? v.substring(0, 50) : v;
      });

      _tryMatchField(line.text, 'weather', _patterns['weather']!, matchedFields, (v) {
        weather = v.length > 30 ? v.substring(0, 30) : v;
      });

      _tryMatchField(line.text, 'lighting', _patterns['lighting']!, matchedFields, (v) {
        lighting = v.length > 30 ? v.substring(0, 30) : v;
      });
    }

    // === Phase 2: Cross-line completion ===
    // If a keyword appears on a line without a value, check the next line.
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].text;
      final nextLine = (i + 1 < lines.length) ? lines[i + 1].text : null;

      if (nextLine == null) continue;

      _tryCrossLine(line, nextLine, 'iso', _patterns['iso']!, matchedFields, (v) {
        iso = int.tryParse(v);
        if (iso != null) matchedFields.add('iso');
      });

      _tryCrossLine(line, nextLine, 'shutterSpeed', _patterns['shutterSpeed']!, matchedFields, (v) {
        shutterSpeed = ParamTextParser.formatShutter(v);
        if (shutterSpeed != null) matchedFields.add('shutterSpeed');
      });

      _tryCrossLine(line, nextLine, 'aperture', _patterns['aperture']!, matchedFields, (v) {
        final fNum = double.tryParse(v);
        if (fNum != null && fNum >= 1.0 && fNum <= 32.0) {
          aperture = 'f/$v';
          matchedFields.add('aperture');
        }
      });

      _tryCrossLine(line, nextLine, 'focalLength', _patterns['focalLength']!, matchedFields, (v) {
        final fl = double.tryParse(v);
        if (fl != null && fl >= 1 && fl <= 1200) {
          focalLength = '${v}mm';
          matchedFields.add('focalLength');
        }
      });

      _tryCrossLine(line, nextLine, 'whiteBalance', _patterns['whiteBalance']!, matchedFields, (v) {
        final temp = int.tryParse(v);
        if (temp != null && temp >= 1 && temp <= 15000) {
          whiteBalance = temp;
          matchedFields.add('whiteBalance');
        }
      });

      _tryCrossLine(line, nextLine, 'exposureComp', _patterns['exposureComp']!, matchedFields, (v) {
        final ev = double.tryParse(v);
        if (ev != null && ev >= -5.0 && ev <= 5.0) {
          exposureComp = ev >= 0 ? '+${ev.toStringAsFixed(1)}' : ev.toStringAsFixed(1);
          matchedFields.add('exposureComp');
        }
      });
    }

    // Device model — scan all lines
    if (!matchedFields.contains('deviceModel')) {
      final devM = RegExp(
        r'(iPhone\s*\d+\s*(?:Pro\s*(?:Max)?|Plus|mini)?|Sony\s*\w+|Canon\s*\w+|Nikon\s*\w+|Fuji\s*\w+|华为\s*\w+|小米\s*\w+|OPPO\s*\w+|vivo\s*\w+|Samsung\s*Galaxy\s*\w+)',
        caseSensitive: false,
      ).firstMatch(fullNormalized);
      if (devM != null) {
        deviceModel = devM.group(1)!.trim();
        matchedFields.add('deviceModel');
      }
    }

    // === Phase 3: Bare-value fallback ===
    if (!matchedFields.contains('aperture')) {
      final bareApM = RegExp(r'\bf/(\d+\.?\d*)', caseSensitive: false)
          .firstMatch(fullNormalized);
      if (bareApM != null) {
        final val = bareApM.group(1)!;
        final fNum = double.tryParse(val);
        if (fNum != null && fNum >= 1.0 && fNum <= 32.0) {
          aperture = 'f/$val';
          matchedFields.add('aperture');
        }
      }
    }

    if (!matchedFields.contains('focalLength')) {
      final bareFlM = RegExp(r'\b(\d+)\s*mm\b', caseSensitive: false)
          .firstMatch(fullNormalized);
      if (bareFlM != null) {
        final val = bareFlM.group(1)!;
        final fl = double.tryParse(val);
        if (fl != null && fl >= 1 && fl <= 1200) {
          focalLength = '${val}mm';
          matchedFields.add('focalLength');
        }
      }
    }

    if (!matchedFields.contains('shutterSpeed')) {
      final bareSsM = RegExp(r'\b(1/\d{1,4})\s*["s]?\b').firstMatch(fullNormalized);
      if (bareSsM != null) {
        shutterSpeed = ParamTextParser.formatShutter(bareSsM.group(1)!);
        if (shutterSpeed != null) matchedFields.add('shutterSpeed');
      }
    }

    // === Phase 4: Full-text regex fallback ===
    // Use ParamTextParser for any fields still unmatched.
    final textResult = ParamTextParser.parse(fullText);

    if (!matchedFields.contains('iso') && textResult.iso != null) {
      iso = textResult.iso;
    }
    if (!matchedFields.contains('shutterSpeed') && textResult.shutterSpeed != null) {
      shutterSpeed = textResult.shutterSpeed;
    }
    if (!matchedFields.contains('aperture') && textResult.aperture != null) {
      aperture = textResult.aperture;
    }
    if (!matchedFields.contains('focalLength') && textResult.focalLength != null) {
      focalLength = textResult.focalLength;
    }
    if (!matchedFields.contains('whiteBalance') && textResult.whiteBalance != null) {
      whiteBalance = textResult.whiteBalance;
    }
    if (!matchedFields.contains('exposureComp') && textResult.exposureComp != null) {
      exposureComp = textResult.exposureComp;
    }
    if (!matchedFields.contains('deviceModel') && textResult.deviceModel != null) {
      deviceModel = textResult.deviceModel;
    }
    if (!matchedFields.contains('tone') && textResult.tone != null) {
      tone = textResult.tone;
    }
    if (!matchedFields.contains('colorTemp') && textResult.colorTemp != null) {
      colorTemp = textResult.colorTemp;
    }
    if (!matchedFields.contains('colorTone') && textResult.colorTone != null) {
      colorTone = textResult.colorTone;
    }
    if (!matchedFields.contains('vibrance') && textResult.vibrance != null) {
      vibrance = textResult.vibrance;
    }
    if (!matchedFields.contains('texture') && textResult.texture != null) {
      texture = textResult.texture;
    }
    if (!matchedFields.contains('location') && textResult.location != null) {
      location = textResult.location;
    }
    if (!matchedFields.contains('weather') && textResult.weather != null) {
      weather = textResult.weather;
    }
    if (!matchedFields.contains('lighting') && textResult.lighting != null) {
      lighting = textResult.lighting;
    }

    // === Phase 5: Preset name + userNotes ===
    String? presetName;
    if (lines.isNotEmpty) {
      final first = lines.first.text;
      if (!RegExp(r'\d').hasMatch(first) &&
          !_allKeywords.any((k) => first.toLowerCase().contains(k.toLowerCase())) &&
          first.length <= 30) {
        presetName = first;
      }
    }

    String? userNotes;
    final unmatched = <String>[];
    for (final line in lines) {
      final t = line.text;
      if (t.isEmpty || t == presetName) continue;
      final hasKeyword = _allKeywords.any((k) => t.toLowerCase().contains(k.toLowerCase()));
      final hasBareValue = RegExp(r'\bf/\d+').hasMatch(t) || RegExp(r'\d+mm').hasMatch(t);
      if (!hasKeyword && !hasBareValue) {
        unmatched.add(t);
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

  /// Try matching a field in a line using keyword + value regex.
  static void _tryMatchField(
    String lineText,
    String fieldName,
    _FieldPattern pattern,
    Set<String> matchedFields,
    void Function(String value) onMatch,
  ) {
    if (matchedFields.contains(fieldName)) return;
    if (!pattern.keyword.hasMatch(lineText)) return;

    final m = pattern.value.firstMatch(lineText);
    if (m != null && m.groupCount >= 1) {
      onMatch(m.group(1)!);
      if (!matchedFields.contains(fieldName)) matchedFields.add(fieldName);
    }
  }

  /// Cross-line: keyword on current line, value on next line.
  static void _tryCrossLine(
    String lineText,
    String nextLine,
    String fieldName,
    _FieldPattern pattern,
    Set<String> matchedFields,
    void Function(String value) onMatch,
  ) {
    if (matchedFields.contains(fieldName)) return;
    if (!pattern.keyword.hasMatch(lineText)) return;
    // Keyword found but no value on same line
    if (pattern.value.hasMatch(lineText)) return;

    // Try value patterns on next line
    final nextM = pattern.value.firstMatch(nextLine);
    if (nextM != null && nextM.groupCount >= 1) {
      onMatch(nextM.group(1)!);
    } else {
      // Try simpler value patterns
      final simpleM = RegExp(r'([+-]?\d+\.?\d*(?:/\d+)?)').firstMatch(nextLine);
      if (simpleM != null) {
        onMatch(simpleM.group(1)!);
      }
    }
  }

  static const _allKeywords = [
    'iso', '快门', 'shutter', '光圈', 'aperture', '焦距', 'focal',
    '白平衡', 'wb', '曝光补偿', 'ev', '色调', '色温偏移', '色调风格',
    '自然饱和度', '纹理', '地点', 'location', '天气', 'weather',
    '光线', 'lighting', '光源', 'iPhone', 'Sony', 'Canon', 'Nikon',
    'Fuji', '华为', '小米', 'OPPO', 'vivo', 'Samsung', 'Pro',
  ];

  static Map<String, _FieldPattern> get _patterns => {
    'iso': _FieldPattern(
      keyword: RegExp(r'iso', caseSensitive: false),
      value: RegExp(r'iso[:：\s]*(\d{2,5})', caseSensitive: false),
    ),
    'shutterSpeed': _FieldPattern(
      keyword: RegExp(r'快门|ss|shutter|速度|曝光时间', caseSensitive: false),
      value: RegExp(r'(?:快门|ss|shutter|速度|曝光时间)[:：\s]*(\d+(?:\.\d+)?(?:/\d+)?)\s*["s"]?', caseSensitive: false),
    ),
    'aperture': _FieldPattern(
      keyword: RegExp(r'光圈|aperture', caseSensitive: false),
      value: RegExp(r'(?:光圈|aperture)[:：\s]*f/?(\d+\.?\d*)', caseSensitive: false),
    ),
    'focalLength': _FieldPattern(
      keyword: RegExp(r'焦距|fl|focal', caseSensitive: false),
      value: RegExp(r'(?:焦距|fl|focal)[:：\s]*(\d+\.?\d*)\s*(?:mm)?', caseSensitive: false),
    ),
    'whiteBalance': _FieldPattern(
      keyword: RegExp(r'白平衡|色温|wb|white\s*balance', caseSensitive: false),
      value: RegExp(r'(?:白平衡|色温|wb|white\s*balance)[:：\s]*(\d+\.?\d*)\s*[kK]?', caseSensitive: false),
    ),
    'exposureComp': _FieldPattern(
      keyword: RegExp(r'曝光补偿|\bev\b|exposure\s*comp', caseSensitive: false),
      value: RegExp(r'(?:曝光补偿|\bev\b|exposure\s*comp)[:：\s]*([+-]?\d+\.?\d*)', caseSensitive: false),
    ),
    'tone': _FieldPattern(
      keyword: RegExp(r'色调'),
      value: RegExp(r'色调[:：\s]*(-?\d+)'),
    ),
    'colorTemp': _FieldPattern(
      keyword: RegExp(r'色温偏移'),
      value: RegExp(r'色温偏移[:：\s]*(-?\d+)'),
    ),
    'colorTone': _FieldPattern(
      keyword: RegExp(r'色调风格'),
      value: RegExp(r'色调风格[:：\s]*(\d+)'),
    ),
    'vibrance': _FieldPattern(
      keyword: RegExp(r'自然饱和度'),
      value: RegExp(r'自然饱和度[:：\s]*(-?\d+)'),
    ),
    'texture': _FieldPattern(
      keyword: RegExp(r'纹理'),
      value: RegExp(r'纹理[:：\s]*(-?\d+)'),
    ),
    'location': _FieldPattern(
      keyword: RegExp(r'地点|location|拍摄地|地址', caseSensitive: false),
      value: RegExp(r'(?:地点|location|拍摄地|地址)[:：\s]+(.+?)(?=\s*[|｜·•]|\s*(?:天气|weather|光线|lighting|光源)|$)', caseSensitive: false),
    ),
    'weather': _FieldPattern(
      keyword: RegExp(r'天气|weather', caseSensitive: false),
      value: RegExp(r'(?:天气|weather)[:：\s]+(.+?)(?=\s*[|｜·•]|\s*(?:光线|lighting|光源|地点|location)|$)', caseSensitive: false),
    ),
    'lighting': _FieldPattern(
      keyword: RegExp(r'光线|lighting|光源', caseSensitive: false),
      value: RegExp(r'(?:光线|lighting|光源)[:：\s]+(.+?)(?=\s*[|｜·•]|\s*(?:地点|location|天气|weather)|$)', caseSensitive: false),
    ),
  };
}

class _OcrLine {
  const _OcrLine(this.text, this.source);
  final String text;
  final TextLine source;
}
