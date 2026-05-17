class StyleParams {
  const StyleParams({
    this.tone,
    this.colorTemp,
    this.colorTone,
    this.vibrance,
    this.texture,
  });

  static const _unset = Object();

  final int? tone;
  final int? colorTemp;
  final int? colorTone;
  final int? vibrance;
  final int? texture;

  StyleParams copyWith({
    Object? tone = _unset,
    Object? colorTemp = _unset,
    Object? colorTone = _unset,
    Object? vibrance = _unset,
    Object? texture = _unset,
  }) =>
      StyleParams(
        tone: tone == _unset ? this.tone : tone as int?,
        colorTemp: colorTemp == _unset ? this.colorTemp : colorTemp as int?,
        colorTone:
            colorTone == _unset ? this.colorTone : colorTone as int?,
        vibrance:
            vibrance == _unset ? this.vibrance : vibrance as int?,
        texture: texture == _unset ? this.texture : texture as int?,
      );

  Map<String, dynamic> toMap() => {
        'tone': tone,
        'colorTemp': colorTemp,
        'colorTone': colorTone,
        'vibrance': vibrance,
        'texture': texture,
      };

  static StyleParams? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    return StyleParams(
      tone: map['tone'] as int?,
      colorTemp: map['colorTemp'] as int?,
      colorTone: map['colorTone'] as int?,
      vibrance: map['vibrance'] as int?,
      texture: map['texture'] as int?,
    );
  }
}
