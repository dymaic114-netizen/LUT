import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:flutter/services.dart';

class ClipboardFormatter {
  static String formatForClipboard(PresetCard card) {
    final lines = <String>[];

    lines.add('📷 ${card.name}');

    final p = card.parameters;
    if (p != null) {
      final coreParts = <String>[];
      if (p.iso != null) coreParts.add('ISO:${p.iso}');
      if (p.shutterSpeed != null) coreParts.add('快门:${p.shutterSpeed}');
      if (p.aperture != null) coreParts.add('光圈:f/${p.aperture}');
      if (p.focalLength != null) coreParts.add('焦距:${p.focalLength}');
      if (coreParts.isNotEmpty) lines.add(coreParts.join(' | '));

      final expParts = <String>[];
      if (p.whiteBalance != null) expParts.add('白平衡:${p.whiteBalance}K');
      if (p.exposureComp != null) expParts.add('曝光补偿:${p.exposureComp}');
      if (p.focusMode != null) expParts.add('对焦:${p.focusMode}');
      if (expParts.isNotEmpty) lines.add(expParts.join(' | '));

      if (p.deviceModel != null) lines.add('📱 ${p.deviceModel}');
    }

    final n = card.notes;
    if (n != null) {
      final noteParts = <String>[];
      if (n.location != null) noteParts.add('📍 ${n.location}');
      if (n.weather != null) noteParts.add('🌤 ${n.weather}');
      if (n.lighting != null) noteParts.add('💡 ${n.lighting}');
      if (n.accessories != null) noteParts.add('🎒 ${n.accessories}');
      if (n.userNotes != null) noteParts.add('📝 ${n.userNotes}');
      if (noteParts.isNotEmpty) lines.add(noteParts.join(' | '));
    }

    if (card.tags.isNotEmpty) {
      lines.add('#${card.tags.join(' #')}');
    }

    return lines.join('\n');
  }

  static Future<void> copy(PresetCard card) async {
    final text = formatForClipboard(card);
    await Clipboard.setData(ClipboardData(text: text));
  }
}
