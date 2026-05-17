import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/presentation/templates/dark_template.dart';
import 'package:camera_param_carrier/presentation/templates/pure_white_template.dart';
import 'package:camera_param_carrier/presentation/templates/retro_template.dart';
import 'package:flutter/material.dart';

enum TemplateStyle { pureWhite, dark, retro }

class TemplateData {
  const TemplateData({
    this.sampleImagePath,
    required this.card,
    required this.style,
  });

  final String? sampleImagePath;
  final PresetCard card;
  final TemplateStyle style;
}

Widget buildTemplate(
  BuildContext context,
  TemplateData data, {
  bool isExport = false,
}) {
  final width = isExport ? 1080.0 : MediaQuery.of(context).size.width;

  return SizedBox(
    width: width,
    child: switch (data.style) {
      TemplateStyle.pureWhite => buildPureWhiteTemplate(
          context,
          data,
          width: width,
        ),
      TemplateStyle.dark => buildDarkTemplate(
          context,
          data,
          width: width,
        ),
      TemplateStyle.retro => buildRetroTemplate(
          context,
          data,
          width: width,
        ),
    },
  );
}
