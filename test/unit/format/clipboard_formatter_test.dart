import 'package:camera_param_carrier/core/utils/clipboard_formatter.dart';
import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClipboardFormatter', () {
    test('完整参数格式化，所有字段非空', () {
      final card = PresetCard(
        id: 1,
        uuid: 'test-uuid',
        name: '人像街拍',
        type: PresetType.manual,
        tags: ['人像', '街拍'],
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
        parameters: const CameraParams(
          iso: 400,
          shutterSpeed: '1/250',
          aperture: '2.8',
          focalLength: '85mm',
          whiteBalance: 5600,
          exposureComp: '+0.3',
          focusMode: 'AF-C',
          deviceModel: 'Sony A7M4',
        ),
        notes: const PresetNotes(
          location: '上海外滩',
          weather: '多云',
          lighting: '侧逆光',
          accessories: 'ND滤镜',
          userNotes: '傍晚拍摄',
        ),
      );

      final result = ClipboardFormatter.formatForClipboard(card);

      expect(result, contains('📷 人像街拍'));
      expect(result, contains('ISO:400'));
      expect(result, contains('快门:1/250'));
      expect(result, contains('光圈:f/2.8'));
      expect(result, contains('焦距:85mm'));
      expect(result, contains('白平衡:5600K'));
      expect(result, contains('曝光补偿:+0.3'));
      expect(result, contains('对焦:AF-C'));
      expect(result, contains('📱 Sony A7M4'));
      expect(result, contains('📍 上海外滩'));
      expect(result, contains('🌤 多云'));
      expect(result, contains('💡 侧逆光'));
      expect(result, contains('🎒 ND滤镜'));
      expect(result, contains('📝 傍晚拍摄'));
      expect(result, contains('#人像 #街拍'));
    });

    test('部分字段 null，跳过空字段', () {
      final card = PresetCard(
        id: 1,
        uuid: 'test-uuid',
        name: '简单预设',
        type: PresetType.style,
        tags: [],
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
        parameters: const CameraParams(
          iso: 100,
          aperture: '1.8',
        ),
      );

      final result = ClipboardFormatter.formatForClipboard(card);

      expect(result, contains('📷 简单预设'));
      expect(result, contains('ISO:100'));
      expect(result, contains('光圈:f/1.8'));
      expect(result, isNot(contains('快门:')));
      expect(result, isNot(contains('白平衡:')));
      expect(result, isNot(contains('📱')));
      expect(result, isNot(contains('📍')));
      expect(result, isNot(contains('#')));
    });

    test('全部 null 不崩溃', () {
      final card = PresetCard(
        id: 1,
        uuid: 'test-uuid',
        name: '空预设',
        type: PresetType.manual,
        tags: [],
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

      final result = ClipboardFormatter.formatForClipboard(card);

      expect(result, '📷 空预设');
      expect(result, isNot(contains('ISO')));
      expect(result, isNot(contains('📍')));
    });
  });
}
