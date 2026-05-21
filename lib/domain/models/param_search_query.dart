class ParamSearchQuery {
  const ParamSearchQuery({
    this.isoMin,
    this.isoMax,
    this.apertureMin,
    this.apertureMax,
    this.focalMin,
    this.focalMax,
    this.minRating,
  });

  final int? isoMin;
  final int? isoMax;
  final double? apertureMin;
  final double? apertureMax;
  final double? focalMin;
  final double? focalMax;
  final int? minRating;

  bool get hasAnyFilter =>
      isoMin != null ||
      isoMax != null ||
      apertureMin != null ||
      apertureMax != null ||
      focalMin != null ||
      focalMax != null ||
      minRating != null;

  ParamSearchQuery copyWith({
    int? isoMin,
    int? isoMax,
    double? apertureMin,
    double? apertureMax,
    double? focalMin,
    double? focalMax,
    int? minRating,
    bool clearIso = false,
    bool clearAperture = false,
    bool clearFocal = false,
    bool clearRating = false,
  }) {
    return ParamSearchQuery(
      isoMin: clearIso ? null : (isoMin ?? this.isoMin),
      isoMax: clearIso ? null : (isoMax ?? this.isoMax),
      apertureMin: clearAperture ? null : (apertureMin ?? this.apertureMin),
      apertureMax: clearAperture ? null : (apertureMax ?? this.apertureMax),
      focalMin: clearFocal ? null : (focalMin ?? this.focalMin),
      focalMax: clearFocal ? null : (focalMax ?? this.focalMax),
      minRating: clearRating ? null : (minRating ?? this.minRating),
    );
  }
}
