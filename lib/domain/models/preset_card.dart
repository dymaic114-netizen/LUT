import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';

class PresetCard {
  PresetCard({
    required this.id,
    required this.uuid,
    required this.name,
    required this.type,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.sampleImagePath,
    this.thumbnailPath,
    this.parameters,
    this.styleParams,
    this.notes,
    this.lutFilePath,
    this.userRating,
  });

  static const _unset = Object();

  final int id;
  final String uuid;
  final String name;
  final PresetType type;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? sampleImagePath;
  final String? thumbnailPath;
  final CameraParams? parameters;
  final StyleParams? styleParams;
  final PresetNotes? notes;
  final String? lutFilePath;
  final int? userRating; // 1-5 stars, null = unrated

  PresetCard copyWith({
    int? id,
    String? uuid,
    String? name,
    PresetType? type,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? sampleImagePath = _unset,
    Object? thumbnailPath = _unset,
    Object? parameters = _unset,
    Object? styleParams = _unset,
    Object? notes = _unset,
    Object? lutFilePath = _unset,
    Object? userRating = _unset,
  }) =>
      PresetCard(
        id: id ?? this.id,
        uuid: uuid ?? this.uuid,
        name: name ?? this.name,
        type: type ?? this.type,
        tags: tags ?? this.tags,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        sampleImagePath: sampleImagePath == _unset
            ? this.sampleImagePath
            : sampleImagePath as String?,
        thumbnailPath: thumbnailPath == _unset
            ? this.thumbnailPath
            : thumbnailPath as String?,
        parameters:
            parameters == _unset ? this.parameters : parameters as CameraParams?,
        styleParams: styleParams == _unset
            ? this.styleParams
            : styleParams as StyleParams?,
        notes: notes == _unset ? this.notes : notes as PresetNotes?,
        lutFilePath:
            lutFilePath == _unset ? this.lutFilePath : lutFilePath as String?,
        userRating:
            userRating == _unset ? this.userRating : userRating as int?,
      );
}
