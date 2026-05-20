import 'package:camera_param_carrier/data/services/ocr_param_parser.dart';
import 'package:camera_param_carrier/data/services/param_text_parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Helper to construct a RecognizedText from lines of text.
RecognizedText _buildRecognizedText(List<String> lineTexts) {
  final lines = <Map<String, dynamic>>[];
  for (final t in lineTexts) {
    lines.add({
      'text': t,
      'rect': {'left': 0, 'top': 0, 'right': 100, 'bottom': 20},
      'recognizedLanguages': [],
      'points': [],
      'elements': [
        {
          'text': t,
          'rect': {'left': 0, 'top': 0, 'right': 100, 'bottom': 20},
          'recognizedLanguages': [],
          'points': [],
          'confidence': 0.9,
          'angle': 0.0,
          'symbols': [],
        }
      ],
    });
  }

  final fullText = lineTexts.join('\n');
  final json = {
    'text': fullText,
    'blocks': [
      {
        'text': fullText,
        'rect': {'left': 0, 'top': 0, 'right': 100, 'bottom': 200},
        'recognizedLanguages': [],
        'points': [],
        'lines': lines,
      }
    ],
  };

  return RecognizedText.fromJson(json);
}

void main() {
  group('OcrParamParser', () {
    test('Phase 1: per-line keyword positioning extracts all fields', () {
      final ocr = _buildRecognizedText([
        '猫',
        'ISO: 1600 | 快门: 2" | 光圈: f/1.8 | 焦距: 2 | 白平衡: 1K | 曝光补偿: 0',
        '色调: 13 | 色温偏移: 7 | 色调风格: 1 | 自然饱和度: 1 | 纹理: 1',
        '南京 | 雨 | 暗',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.presetName, '猫');
      expect(r.iso, 1600);
      expect(r.shutterSpeed, '2"');
      expect(r.aperture, 'f/1.8');
      expect(r.focalLength, '2mm');
      expect(r.whiteBalance, 1);
      expect(r.exposureComp, '+0.0');
      expect(r.tone, 13);
      expect(r.colorTemp, 7);
      expect(r.colorTone, 1);
      expect(r.vibrance, 1);
      expect(r.texture, 1);
    });

    test('Phase 1: separate lines per field', () {
      final ocr = _buildRecognizedText([
        'ISO: 400',
        '快门: 1/320',
        '光圈: f/2.8',
        '焦距: 50mm',
        '白平衡: 5500K',
        '曝光补偿: -1.3',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.iso, 400);
      expect(r.shutterSpeed, '1/320"');
      expect(r.aperture, 'f/2.8');
      expect(r.focalLength, '50mm');
      expect(r.whiteBalance, 5500);
      expect(r.exposureComp, '-1.3');
    });

    test('Phase 2: cross-line completion when keyword and value on separate lines', () {
      final ocr = _buildRecognizedText([
        'ISO',
        '1600',
        '快门',
        '1/125',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.iso, 1600);
      expect(r.shutterSpeed, '1/125"');
    });

    test('Phase 3: bare value fallback', () {
      final ocr = _buildRecognizedText([
        'f/2.0  35mm  1/250',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.aperture, 'f/2.0');
      expect(r.focalLength, '35mm');
      expect(r.shutterSpeed, '1/250"');
    });

    test('Phase 4: full-text regex fallback for fields missed by Phase 1-3', () {
      // Simulate OCR where lines don't have keywords but full text does
      final ocr = _buildRecognizedText([
        'iso400 · 1/320s · f/1.8 · 24mm',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.iso, 400);
      expect(r.aperture, 'f/1.8');
      expect(r.focalLength, '24mm');
    });

    test('device model detection', () {
      final ocr = _buildRecognizedText([
        'iPhone 15 Pro Max',
        'ISO: 200  f/2.2',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.deviceModel, 'iPhone 15 Pro Max');
      expect(r.iso, 200);
      expect(r.aperture, 'f/2.2');
    });

    test('notes with keywords extracted correctly', () {
      final ocr = _buildRecognizedText([
        '地点:上海 | 天气:晴 | 光线:逆光',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.location, '上海');
      expect(r.weather, '晴');
      expect(r.lighting, '逆光');
    });

    test('preset name from first line without numbers or keywords', () {
      final ocr = _buildRecognizedText([
        '日落',
        'ISO 200 | f/2.8',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.presetName, '日落');
      expect(r.iso, 200);
      expect(r.aperture, 'f/2.8');
    });

    test('empty OCR returns empty result', () {
      final ocr = _buildRecognizedText([]);
      final r = OcrParamParser.parse(ocr);
      expect(r.hasAny, false);
    });

    test('style params extracted', () {
      final ocr = _buildRecognizedText([
        '色调: 13 | 色温偏移: 7 | 色调风格: 1 | 自然饱和度: -3 | 纹理: 5',
      ]);

      final r = OcrParamParser.parse(ocr);

      expect(r.tone, 13);
      expect(r.colorTemp, 7);
      expect(r.colorTone, 1);
      expect(r.vibrance, -3);
      expect(r.texture, 5);
    });
  });

  group('ParamTextParser regression', () {
    test('still works for text paste', () {
      const text = '猫\n'
          'ISO: 1600 | 快门: 2" | 光圈: f/1.8 | 焦距: 2 | 白平衡: 1K | 曝光补偿: 0\n'
          '色调: 13 | 色温偏移: 7 | 色调风格: 1 | 自然饱和度: 1 | 纹理: 1\n'
          '南京 | 雨 | 暗';

      final r = ParamTextParser.parse(text);

      expect(r.presetName, '猫');
      expect(r.iso, 1600);
      expect(r.shutterSpeed, '2"');
      expect(r.aperture, 'f/1.8');
      expect(r.focalLength, '2mm');
      expect(r.whiteBalance, 1);
      expect(r.exposureComp, '+0.0');
      expect(r.tone, 13);
      expect(r.colorTemp, 7);
      expect(r.colorTone, 1);
      expect(r.vibrance, 1);
      expect(r.texture, 1);
    });
  });
}
