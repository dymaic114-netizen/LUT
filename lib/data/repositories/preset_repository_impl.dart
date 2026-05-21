import 'package:camera_param_carrier/data/datasources/file_datasource.dart';
import 'package:camera_param_carrier/data/datasources/isar_datasource.dart';
import 'package:camera_param_carrier/data/models/preset_card_isar.dart';
import 'package:camera_param_carrier/domain/models/param_search_query.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/repositories/preset_repository.dart';
import 'package:isar/isar.dart';

PresetCardIsar _toIsar(PresetCard card, {bool isNew = false}) {
  final sanitizedTags = card.tags
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toSet()
      .toList()
      .take(10)
      .toList();

  final isar = PresetCardIsar()
    ..id = isNew ? Isar.autoIncrement : card.id
    ..uuid = card.uuid
    ..name = card.name
    ..typeIndex = card.type.index
    ..tags = sanitizedTags
    ..createdAt = card.createdAt
    ..updatedAt = card.updatedAt
    ..sampleImagePath = card.sampleImagePath
    ..thumbnailPath = card.thumbnailPath
    ..lutFilePath = card.lutFilePath
    ..userRating = card.userRating;
  if (card.parameters != null) {
    isar.parameters = CameraParamsIsar.fromDomain(card.parameters!);
  }
  if (card.styleParams != null) {
    isar.styleParams = StyleParamsIsar.fromDomain(card.styleParams!);
  }
  if (card.notes != null) {
    isar.notes = PresetNotesIsar.fromDomain(card.notes!);
  }
  return isar;
}

class PresetRepositoryImpl implements PresetRepository {
  PresetRepositoryImpl(this._isarDs, this._fileDs);

  final IsarDataSource _isarDs;
  final FileDataSource _fileDs;

  @override
  Future<List<PresetCard>> queryPresets({
    PresetType? type,
    List<String>? tags,
  }) async {
    final typeIndex = type?.index;
    final results = await _isarDs.query(typeIndex: typeIndex, tags: tags);
    return results.map((e) => e.toDomain()).toList();
  }

  @override
  Future<PresetCard?> getByUuid(String uuid) async {
    final isar = await _isarDs.getByUuid(uuid);
    return isar?.toDomain();
  }

  @override
  Future<PresetCard> insert(PresetCard card) async {
    String? samplePath = card.sampleImagePath;
    String? thumbPath;

    if (samplePath != null) {
      samplePath = await _fileDs.copyToAppDir(samplePath, card.uuid);
      thumbPath =
          await _fileDs.generateThumbnail(samplePath, card.uuid);
    }

    final now = DateTime.now();
    final updated = card.copyWith(
      sampleImagePath: samplePath,
      thumbnailPath: thumbPath,
      createdAt: now,
      updatedAt: now,
    );

    final isarId = await _isarDs.put(_toIsar(updated, isNew: true));
    return updated.copyWith(id: isarId);
  }

  @override
  Future<void> update(PresetCard card) async {
    final oldIsar = await _isarDs.getByUuid(card.uuid);
    final oldCard = oldIsar?.toDomain();

    PresetCard updated = card.copyWith(updatedAt: DateTime.now());

    if (oldCard != null &&
        card.sampleImagePath != null &&
        card.sampleImagePath != oldCard.sampleImagePath) {
      final copiedPath = await _fileDs.copyToAppDir(
        card.sampleImagePath!,
        card.uuid,
      );
      final thumbPath = await _fileDs.generateThumbnail(
        copiedPath,
        card.uuid,
      );
      updated = updated.copyWith(
        sampleImagePath: copiedPath,
        thumbnailPath: thumbPath,
      );
    }

    await _isarDs.put(_toIsar(updated));

    if (oldCard != null) {
      await _cleanupStaleFiles(oldCard, updated);
    }
  }

  @override
  Future<void> delete(String uuid) async {
    final isar = await _isarDs.getByUuid(uuid);
    if (isar == null) return;
    final card = isar.toDomain();
    await _cleanupAssociatedFiles(card);
    await _isarDs.deleteById(card.id);
  }

  @override
  Future<void> deleteAll(List<String> uuids) async {
    for (final uuid in uuids) {
      await delete(uuid);
    }
  }

  @override
  Future<List<String>> getAllTags() async {
    final freq = await _isarDs.getTagFrequency();
    return freq.keys.toList();
  }

  Future<void> _cleanupAssociatedFiles(PresetCard card) async {
    await _fileDs.deleteFile(card.sampleImagePath);
    await _fileDs.deleteFile(card.thumbnailPath);
  }

  Future<void> _cleanupStaleFiles(PresetCard oldCard, PresetCard newCard) async {
    if (oldCard.sampleImagePath != null &&
        oldCard.sampleImagePath != newCard.sampleImagePath) {
      await _fileDs.deleteFile(oldCard.sampleImagePath);
    }
    if (oldCard.thumbnailPath != null &&
        oldCard.thumbnailPath != newCard.thumbnailPath) {
      await _fileDs.deleteFile(oldCard.thumbnailPath);
    }
  }

  @override
  Future<List<PresetCard>> searchByParams(ParamSearchQuery query) async {
    final all = await _isarDs.getAll();
    return all.where((isar) {
      final p = isar.parameters;
      if (p == null) return false;

      if (query.isoMin != null || query.isoMax != null) {
        if (p.iso == null) return false;
        if (query.isoMin != null && p.iso! < query.isoMin!) return false;
        if (query.isoMax != null && p.iso! > query.isoMax!) return false;
      }

      if (query.apertureMin != null || query.apertureMax != null) {
        if (p.aperture == null) return false;
        final fNum = _parseAperture(p.aperture!);
        if (fNum == null) return false;
        if (query.apertureMin != null && fNum < query.apertureMin!) return false;
        if (query.apertureMax != null && fNum > query.apertureMax!) return false;
      }

      if (query.focalMin != null || query.focalMax != null) {
        if (p.focalLength == null) return false;
        final focal = _parseFocalLength(p.focalLength!);
        if (focal == null) return false;
        if (query.focalMin != null && focal < query.focalMin!) return false;
        if (query.focalMax != null && focal > query.focalMax!) return false;
      }

      if (query.minRating != null) {
        if (isar.userRating == null || isar.userRating! < query.minRating!) {
          return false;
        }
      }

      return true;
    }).map((e) => e.toDomain()).toList();
  }

  double? _parseAperture(String aperture) {
    final match = RegExp(r'f/([\d.]+)').firstMatch(aperture);
    if (match != null) return double.tryParse(match.group(1)!);
    return double.tryParse(aperture);
  }

  double? _parseFocalLength(String focal) {
    final match = RegExp(r'([\d.]+)').firstMatch(focal);
    if (match != null) return double.tryParse(match.group(1)!);
    return null;
  }
}
