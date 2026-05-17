class CameraParams {
  const CameraParams({
    this.iso,
    this.shutterSpeed,
    this.aperture,
    this.focalLength,
    this.whiteBalance,
    this.exposureComp,
    this.focusMode,
    this.deviceModel,
  });

  static const _unset = Object();

  final int? iso;
  final String? shutterSpeed;
  final String? aperture;
  final String? focalLength;
  final int? whiteBalance;
  final String? exposureComp;
  final String? focusMode;
  final String? deviceModel;

  CameraParams copyWith({
    Object? iso = _unset,
    Object? shutterSpeed = _unset,
    Object? aperture = _unset,
    Object? focalLength = _unset,
    Object? whiteBalance = _unset,
    Object? exposureComp = _unset,
    Object? focusMode = _unset,
    Object? deviceModel = _unset,
  }) =>
      CameraParams(
        iso: iso == _unset ? this.iso : iso as int?,
        shutterSpeed: shutterSpeed == _unset
            ? this.shutterSpeed
            : shutterSpeed as String?,
        aperture: aperture == _unset ? this.aperture : aperture as String?,
        focalLength:
            focalLength == _unset ? this.focalLength : focalLength as String?,
        whiteBalance:
            whiteBalance == _unset ? this.whiteBalance : whiteBalance as int?,
        exposureComp: exposureComp == _unset
            ? this.exposureComp
            : exposureComp as String?,
        focusMode:
            focusMode == _unset ? this.focusMode : focusMode as String?,
        deviceModel: deviceModel == _unset
            ? this.deviceModel
            : deviceModel as String?,
      );

  Map<String, dynamic> toMap() => {
        'iso': iso,
        'shutterSpeed': shutterSpeed,
        'aperture': aperture,
        'focalLength': focalLength,
        'whiteBalance': whiteBalance,
        'exposureComp': exposureComp,
        'focusMode': focusMode,
        'deviceModel': deviceModel,
      };

  static CameraParams? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    return CameraParams(
      iso: map['iso'] as int?,
      shutterSpeed: map['shutterSpeed'] as String?,
      aperture: map['aperture'] as String?,
      focalLength: map['focalLength'] as String?,
      whiteBalance: map['whiteBalance'] as int?,
      exposureComp: map['exposureComp'] as String?,
      focusMode: map['focusMode'] as String?,
      deviceModel: map['deviceModel'] as String?,
    );
  }
}
