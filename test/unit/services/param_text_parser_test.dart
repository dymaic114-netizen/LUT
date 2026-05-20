import 'package:camera_param_carrier/data/services/param_text_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ParamTextParser', () {
    test('parses pipe-separated Chinese params', () {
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
      // No keyword → userNotes, not location/weather/lighting
      expect(r.userNotes, '南京 | 雨 | 暗');
      expect(r.location, isNull);
      expect(r.weather, isNull);
      expect(r.lighting, isNull);
    });

    test('parses space-separated English keywords', () {
      const text = 'ISO 400  ss 1/320  f/1.8  24mm';
      final r = ParamTextParser.parse(text);

      expect(r.iso, 400);
      expect(r.shutterSpeed, '1/320"');
      expect(r.aperture, 'f/1.8');
      expect(r.focalLength, '24mm');
    });

    test('parses dot-separated format with bare values', () {
      const text = 'ISO400 · 1/320s · f/1.8 · 24mm';
      final r = ParamTextParser.parse(text);

      expect(r.iso, 400);
      expect(r.shutterSpeed, '1/320"');
      expect(r.aperture, 'f/1.8');
      expect(r.focalLength, '24mm');
    });

    test('parses device model and bare aperture', () {
      const text = 'iPhone 15 Pro Max | ISO 200 | f/2.2';
      final r = ParamTextParser.parse(text);

      expect(r.deviceModel, 'iPhone 15 Pro Max');
      expect(r.iso, 200);
      expect(r.aperture, 'f/2.2');
    });

    test('parses notes with explicit keywords', () {
      const text = '地点:上海 | 天气:晴 | 光线:逆光';
      final r = ParamTextParser.parse(text);

      expect(r.location, '上海');
      expect(r.weather, '晴');
      expect(r.lighting, '逆光');
    });

    test('parses notes without pipe separators', () {
      const text = '地点:上海 天气:晴 光线:逆光';
      final r = ParamTextParser.parse(text);

      expect(r.location, '上海');
      expect(r.weather, '晴');
      expect(r.lighting, '逆光');
    });

    test('focal length without mm suffix', () {
      const text = '焦距: 50';
      final r = ParamTextParser.parse(text);
      expect(r.focalLength, '50mm');
    });

    test('white balance with K suffix', () {
      const text = '白平衡: 5500K';
      final r = ParamTextParser.parse(text);
      expect(r.whiteBalance, 5500);
    });

    test('exposure compensation negative', () {
      const text = 'ev -1.3';
      final r = ParamTextParser.parse(text);
      expect(r.exposureComp, '-1.3');
    });

    test('empty text returns empty result', () {
      final r = ParamTextParser.parse('');
      expect(r.hasAny, false);
    });

    test('shutter speed decimal format', () {
      const text = '快门 0.5';
      final r = ParamTextParser.parse(text);
      // 0.5s = 1/2s, formatted as fraction
      expect(r.shutterSpeed, '1/2"');
    });

    test('shutter speed fraction format', () {
      const text = 'ss 1/500';
      final r = ParamTextParser.parse(text);
      expect(r.shutterSpeed, '1/500"');
    });

    test('preset name from first segment', () {
      const text = '日落\nISO 200 | f/2.8';
      final r = ParamTextParser.parse(text);
      expect(r.presetName, '日落');
      expect(r.iso, 200);
      expect(r.aperture, 'f/2.8');
    });

    test('unmatched segments go to userNotes', () {
      const text = 'ISO 100 | f/2.0 | 手持 | 三脚架';
      final r = ParamTextParser.parse(text);
      expect(r.iso, 100);
      expect(r.aperture, 'f/2.0');
      expect(r.userNotes, isNotNull);
      expect(r.userNotes!, contains('手持'));
      expect(r.userNotes!, contains('三脚架'));
    });

    test('bracket format', () {
      const text = '【ISO】400 【快门】1/320 【光圈】F1.8';
      final r = ParamTextParser.parse(text);
      expect(r.iso, 400);
      expect(r.shutterSpeed, '1/320"');
      expect(r.aperture, 'f/1.8');
    });
  });
}
