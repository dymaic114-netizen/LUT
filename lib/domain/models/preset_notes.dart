class PresetNotes {
  const PresetNotes({
    this.location,
    this.weather,
    this.lighting,
    this.accessories,
    this.userNotes,
  });

  static const _unset = Object();

  final String? location;
  final String? weather;
  final String? lighting;
  final String? accessories;
  final String? userNotes;

  PresetNotes copyWith({
    Object? location = _unset,
    Object? weather = _unset,
    Object? lighting = _unset,
    Object? accessories = _unset,
    Object? userNotes = _unset,
  }) =>
      PresetNotes(
        location: location == _unset ? this.location : location as String?,
        weather: weather == _unset ? this.weather : weather as String?,
        lighting: lighting == _unset ? this.lighting : lighting as String?,
        accessories:
            accessories == _unset ? this.accessories : accessories as String?,
        userNotes:
            userNotes == _unset ? this.userNotes : userNotes as String?,
      );

  Map<String, dynamic> toMap() => {
        'location': location,
        'weather': weather,
        'lighting': lighting,
        'accessories': accessories,
        'userNotes': userNotes,
      };

  static PresetNotes? fromMap(Map<String, dynamic>? map) {
    if (map == null) return null;
    return PresetNotes(
      location: map['location'] as String?,
      weather: map['weather'] as String?,
      lighting: map['lighting'] as String?,
      accessories: map['accessories'] as String?,
      userNotes: map['userNotes'] as String?,
    );
  }
}
