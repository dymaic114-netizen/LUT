import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';
import 'package:isar/isar.dart';

part 'preset_card_isar.g.dart';

@embedded
class CameraParamsIsar {
  CameraParamsIsar({
    this.iso,
    this.shutterSpeed,
    this.aperture,
    this.focalLength,
    this.whiteBalance,
    this.exposureComp,
    this.focusMode,
    this.deviceModel,
  });

  int? iso;
  String? shutterSpeed;
  String? aperture;
  String? focalLength;
  int? whiteBalance;
  String? exposureComp;
  String? focusMode;
  String? deviceModel;

  CameraParams toDomain() => CameraParams(
        iso: iso,
        shutterSpeed: shutterSpeed,
        aperture: aperture,
        focalLength: focalLength,
        whiteBalance: whiteBalance,
        exposureComp: exposureComp,
        focusMode: focusMode,
        deviceModel: deviceModel,
      );

  static CameraParamsIsar fromDomain(CameraParams params) => CameraParamsIsar(
        iso: params.iso,
        shutterSpeed: params.shutterSpeed,
        aperture: params.aperture,
        focalLength: params.focalLength,
        whiteBalance: params.whiteBalance,
        exposureComp: params.exposureComp,
        focusMode: params.focusMode,
        deviceModel: params.deviceModel,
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

  static CameraParamsIsar fromMap(Map<String, dynamic> map) =>
      CameraParamsIsar(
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

@embedded
class PresetNotesIsar {
  PresetNotesIsar({
    this.location,
    this.weather,
    this.lighting,
    this.accessories,
    this.userNotes,
  });

  String? location;
  String? weather;
  String? lighting;
  String? accessories;
  String? userNotes;

  PresetNotes toDomain() => PresetNotes(
        location: location,
        weather: weather,
        lighting: lighting,
        accessories: accessories,
        userNotes: userNotes,
      );

  static PresetNotesIsar fromDomain(PresetNotes notes) => PresetNotesIsar(
        location: notes.location,
        weather: notes.weather,
        lighting: notes.lighting,
        accessories: notes.accessories,
        userNotes: notes.userNotes,
      );

  Map<String, dynamic> toMap() => {
        'location': location,
        'weather': weather,
        'lighting': lighting,
        'accessories': accessories,
        'userNotes': userNotes,
      };

  static PresetNotesIsar fromMap(Map<String, dynamic> map) =>
      PresetNotesIsar(
        location: map['location'] as String?,
        weather: map['weather'] as String?,
        lighting: map['lighting'] as String?,
        accessories: map['accessories'] as String?,
        userNotes: map['userNotes'] as String?,
      );
}

@embedded
class StyleParamsIsar {
  StyleParamsIsar({
    this.tone,
    this.colorTemp,
    this.colorTone,
    this.vibrance,
    this.texture,
  });

  int? tone;
  int? colorTemp;
  int? colorTone;
  int? vibrance;
  int? texture;

  StyleParams toDomain() => StyleParams(
        tone: tone,
        colorTemp: colorTemp,
        colorTone: colorTone,
        vibrance: vibrance,
        texture: texture,
      );

  static StyleParamsIsar fromDomain(StyleParams params) => StyleParamsIsar(
        tone: params.tone,
        colorTemp: params.colorTemp,
        colorTone: params.colorTone,
        vibrance: params.vibrance,
        texture: params.texture,
      );

  Map<String, dynamic> toMap() => {
        'tone': tone,
        'colorTemp': colorTemp,
        'colorTone': colorTone,
        'vibrance': vibrance,
        'texture': texture,
      };

  static StyleParamsIsar fromMap(Map<String, dynamic> map) =>
      StyleParamsIsar(
        tone: map['tone'] as int?,
        colorTemp: map['colorTemp'] as int?,
        colorTone: map['colorTone'] as int?,
        vibrance: map['vibrance'] as int?,
        texture: map['texture'] as int?,
      );
}

@collection
class PresetCardIsar {
  PresetCardIsar();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String uuid;

  late String name;

  late int typeIndex;

  List<String> tags = [];

  late DateTime createdAt;

  late DateTime updatedAt;

  String? sampleImagePath;

  String? thumbnailPath;

  CameraParamsIsar? parameters;

  StyleParamsIsar? styleParams;

  PresetNotesIsar? notes;

  String? lutFilePath;

  int? userRating;
}

extension PresetCardIsarX on PresetCardIsar {
  PresetCard toDomain() => PresetCard(
        id: id,
        uuid: uuid,
        name: name,
        type: PresetType.values[typeIndex],
        tags: tags,
        createdAt: createdAt,
        updatedAt: updatedAt,
        sampleImagePath: sampleImagePath,
        thumbnailPath: thumbnailPath,
        parameters: parameters?.toDomain(),
        styleParams: styleParams?.toDomain(),
        notes: notes?.toDomain(),
        lutFilePath: lutFilePath,
        userRating: userRating,
      );

  Map<String, dynamic> toMap() => {
        'uuid': uuid,
        'name': name,
        'typeIndex': typeIndex,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'sampleImagePath': sampleImagePath,
        'thumbnailPath': thumbnailPath,
        'parameters': parameters?.toMap(),
        'styleParams': styleParams?.toMap(),
        'notes': notes?.toMap(),
        'lutFilePath': lutFilePath,
        'userRating': userRating,
      };

  static PresetCardIsar fromMap(Map<String, dynamic> map) {
    final isar = PresetCardIsar()
      ..uuid = map['uuid'] as String
      ..name = map['name'] as String
      ..typeIndex = map['typeIndex'] as int
      ..tags = (map['tags'] as List).cast<String>()
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..updatedAt = DateTime.parse(map['updatedAt'] as String)
      ..sampleImagePath = map['sampleImagePath'] as String?
      ..thumbnailPath = map['thumbnailPath'] as String?
      ..lutFilePath = map['lutFilePath'] as String?
      ..userRating = map['userRating'] as int?;
    if (map['parameters'] != null) {
      isar.parameters =
          CameraParamsIsar.fromMap(map['parameters'] as Map<String, dynamic>);
    }
    if (map['styleParams'] != null) {
      isar.styleParams =
          StyleParamsIsar.fromMap(map['styleParams'] as Map<String, dynamic>);
    }
    if (map['notes'] != null) {
      isar.notes =
          PresetNotesIsar.fromMap(map['notes'] as Map<String, dynamic>);
    }
    return isar;
  }
}
