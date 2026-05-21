// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preset_card_isar.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetPresetCardIsarCollection on Isar {
  IsarCollection<PresetCardIsar> get presetCardIsars => this.collection();
}

const PresetCardIsarSchema = CollectionSchema(
  name: r'PresetCardIsar',
  id: 3918580201994099691,
  properties: {
    r'createdAt': PropertySchema(
      id: 0,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'lutFilePath': PropertySchema(
      id: 1,
      name: r'lutFilePath',
      type: IsarType.string,
    ),
    r'name': PropertySchema(
      id: 2,
      name: r'name',
      type: IsarType.string,
    ),
    r'notes': PropertySchema(
      id: 3,
      name: r'notes',
      type: IsarType.object,
      target: r'PresetNotesIsar',
    ),
    r'parameters': PropertySchema(
      id: 4,
      name: r'parameters',
      type: IsarType.object,
      target: r'CameraParamsIsar',
    ),
    r'sampleImagePath': PropertySchema(
      id: 5,
      name: r'sampleImagePath',
      type: IsarType.string,
    ),
    r'styleParams': PropertySchema(
      id: 6,
      name: r'styleParams',
      type: IsarType.object,
      target: r'StyleParamsIsar',
    ),
    r'tags': PropertySchema(
      id: 7,
      name: r'tags',
      type: IsarType.stringList,
    ),
    r'thumbnailPath': PropertySchema(
      id: 8,
      name: r'thumbnailPath',
      type: IsarType.string,
    ),
    r'typeIndex': PropertySchema(
      id: 9,
      name: r'typeIndex',
      type: IsarType.long,
    ),
    r'updatedAt': PropertySchema(
      id: 10,
      name: r'updatedAt',
      type: IsarType.dateTime,
    ),
    r'userRating': PropertySchema(
      id: 11,
      name: r'userRating',
      type: IsarType.long,
    ),
    r'uuid': PropertySchema(
      id: 12,
      name: r'uuid',
      type: IsarType.string,
    )
  },
  estimateSize: _presetCardIsarEstimateSize,
  serialize: _presetCardIsarSerialize,
  deserialize: _presetCardIsarDeserialize,
  deserializeProp: _presetCardIsarDeserializeProp,
  idName: r'id',
  indexes: {
    r'uuid': IndexSchema(
      id: 2134397340427724972,
      name: r'uuid',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'uuid',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {
    r'CameraParamsIsar': CameraParamsIsarSchema,
    r'StyleParamsIsar': StyleParamsIsarSchema,
    r'PresetNotesIsar': PresetNotesIsarSchema
  },
  getId: _presetCardIsarGetId,
  getLinks: _presetCardIsarGetLinks,
  attach: _presetCardIsarAttach,
  version: '3.1.0+1',
);

int _presetCardIsarEstimateSize(
  PresetCardIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.lutFilePath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.name.length * 3;
  {
    final value = object.notes;
    if (value != null) {
      bytesCount += 3 +
          PresetNotesIsarSchema.estimateSize(
              value, allOffsets[PresetNotesIsar]!, allOffsets);
    }
  }
  {
    final value = object.parameters;
    if (value != null) {
      bytesCount += 3 +
          CameraParamsIsarSchema.estimateSize(
              value, allOffsets[CameraParamsIsar]!, allOffsets);
    }
  }
  {
    final value = object.sampleImagePath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.styleParams;
    if (value != null) {
      bytesCount += 3 +
          StyleParamsIsarSchema.estimateSize(
              value, allOffsets[StyleParamsIsar]!, allOffsets);
    }
  }
  bytesCount += 3 + object.tags.length * 3;
  {
    for (var i = 0; i < object.tags.length; i++) {
      final value = object.tags[i];
      bytesCount += value.length * 3;
    }
  }
  {
    final value = object.thumbnailPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.uuid.length * 3;
  return bytesCount;
}

void _presetCardIsarSerialize(
  PresetCardIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.createdAt);
  writer.writeString(offsets[1], object.lutFilePath);
  writer.writeString(offsets[2], object.name);
  writer.writeObject<PresetNotesIsar>(
    offsets[3],
    allOffsets,
    PresetNotesIsarSchema.serialize,
    object.notes,
  );
  writer.writeObject<CameraParamsIsar>(
    offsets[4],
    allOffsets,
    CameraParamsIsarSchema.serialize,
    object.parameters,
  );
  writer.writeString(offsets[5], object.sampleImagePath);
  writer.writeObject<StyleParamsIsar>(
    offsets[6],
    allOffsets,
    StyleParamsIsarSchema.serialize,
    object.styleParams,
  );
  writer.writeStringList(offsets[7], object.tags);
  writer.writeString(offsets[8], object.thumbnailPath);
  writer.writeLong(offsets[9], object.typeIndex);
  writer.writeDateTime(offsets[10], object.updatedAt);
  writer.writeLong(offsets[11], object.userRating);
  writer.writeString(offsets[12], object.uuid);
}

PresetCardIsar _presetCardIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PresetCardIsar();
  object.createdAt = reader.readDateTime(offsets[0]);
  object.id = id;
  object.lutFilePath = reader.readStringOrNull(offsets[1]);
  object.name = reader.readString(offsets[2]);
  object.notes = reader.readObjectOrNull<PresetNotesIsar>(
    offsets[3],
    PresetNotesIsarSchema.deserialize,
    allOffsets,
  );
  object.parameters = reader.readObjectOrNull<CameraParamsIsar>(
    offsets[4],
    CameraParamsIsarSchema.deserialize,
    allOffsets,
  );
  object.sampleImagePath = reader.readStringOrNull(offsets[5]);
  object.styleParams = reader.readObjectOrNull<StyleParamsIsar>(
    offsets[6],
    StyleParamsIsarSchema.deserialize,
    allOffsets,
  );
  object.tags = reader.readStringList(offsets[7]) ?? [];
  object.thumbnailPath = reader.readStringOrNull(offsets[8]);
  object.typeIndex = reader.readLong(offsets[9]);
  object.updatedAt = reader.readDateTime(offsets[10]);
  object.userRating = reader.readLongOrNull(offsets[11]);
  object.uuid = reader.readString(offsets[12]);
  return object;
}

P _presetCardIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readObjectOrNull<PresetNotesIsar>(
        offset,
        PresetNotesIsarSchema.deserialize,
        allOffsets,
      )) as P;
    case 4:
      return (reader.readObjectOrNull<CameraParamsIsar>(
        offset,
        CameraParamsIsarSchema.deserialize,
        allOffsets,
      )) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readObjectOrNull<StyleParamsIsar>(
        offset,
        StyleParamsIsarSchema.deserialize,
        allOffsets,
      )) as P;
    case 7:
      return (reader.readStringList(offset) ?? []) as P;
    case 8:
      return (reader.readStringOrNull(offset)) as P;
    case 9:
      return (reader.readLong(offset)) as P;
    case 10:
      return (reader.readDateTime(offset)) as P;
    case 11:
      return (reader.readLongOrNull(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _presetCardIsarGetId(PresetCardIsar object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _presetCardIsarGetLinks(PresetCardIsar object) {
  return [];
}

void _presetCardIsarAttach(
    IsarCollection<dynamic> col, Id id, PresetCardIsar object) {
  object.id = id;
}

extension PresetCardIsarByIndex on IsarCollection<PresetCardIsar> {
  Future<PresetCardIsar?> getByUuid(String uuid) {
    return getByIndex(r'uuid', [uuid]);
  }

  PresetCardIsar? getByUuidSync(String uuid) {
    return getByIndexSync(r'uuid', [uuid]);
  }

  Future<bool> deleteByUuid(String uuid) {
    return deleteByIndex(r'uuid', [uuid]);
  }

  bool deleteByUuidSync(String uuid) {
    return deleteByIndexSync(r'uuid', [uuid]);
  }

  Future<List<PresetCardIsar?>> getAllByUuid(List<String> uuidValues) {
    final values = uuidValues.map((e) => [e]).toList();
    return getAllByIndex(r'uuid', values);
  }

  List<PresetCardIsar?> getAllByUuidSync(List<String> uuidValues) {
    final values = uuidValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'uuid', values);
  }

  Future<int> deleteAllByUuid(List<String> uuidValues) {
    final values = uuidValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'uuid', values);
  }

  int deleteAllByUuidSync(List<String> uuidValues) {
    final values = uuidValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'uuid', values);
  }

  Future<Id> putByUuid(PresetCardIsar object) {
    return putByIndex(r'uuid', object);
  }

  Id putByUuidSync(PresetCardIsar object, {bool saveLinks = true}) {
    return putByIndexSync(r'uuid', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByUuid(List<PresetCardIsar> objects) {
    return putAllByIndex(r'uuid', objects);
  }

  List<Id> putAllByUuidSync(List<PresetCardIsar> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'uuid', objects, saveLinks: saveLinks);
  }
}

extension PresetCardIsarQueryWhereSort
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QWhere> {
  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension PresetCardIsarQueryWhere
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QWhereClause> {
  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhereClause> idNotEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhereClause> uuidEqualTo(
      String uuid) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'uuid',
        value: [uuid],
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterWhereClause>
      uuidNotEqualTo(String uuid) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uuid',
              lower: [],
              upper: [uuid],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uuid',
              lower: [uuid],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uuid',
              lower: [uuid],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'uuid',
              lower: [],
              upper: [uuid],
              includeUpper: false,
            ));
      }
    });
  }
}

extension PresetCardIsarQueryFilter
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QFilterCondition> {
  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lutFilePath',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lutFilePath',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lutFilePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lutFilePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lutFilePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lutFilePath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'lutFilePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'lutFilePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'lutFilePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'lutFilePath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lutFilePath',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      lutFilePathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'lutFilePath',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      notesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      notesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'notes',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      parametersIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'parameters',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      parametersIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'parameters',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'sampleImagePath',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'sampleImagePath',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sampleImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sampleImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sampleImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sampleImagePath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sampleImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sampleImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sampleImagePath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sampleImagePath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sampleImagePath',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      sampleImagePathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sampleImagePath',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      styleParamsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'styleParams',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      styleParamsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'styleParams',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tags',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'tags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'tags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'tags',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'tags',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tags',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'tags',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        length,
        true,
        length,
        true,
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        0,
        true,
        0,
        true,
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        0,
        false,
        999999,
        true,
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        0,
        true,
        length,
        include,
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        length,
        include,
        999999,
        true,
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      tagsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'tags',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'thumbnailPath',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'thumbnailPath',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'thumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'thumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'thumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'thumbnailPath',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'thumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'thumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'thumbnailPath',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'thumbnailPath',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'thumbnailPath',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      thumbnailPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'thumbnailPath',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      typeIndexEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'typeIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      typeIndexGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'typeIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      typeIndexLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'typeIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      typeIndexBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'typeIndex',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      userRatingIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'userRating',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      userRatingIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'userRating',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      userRatingEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userRating',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      userRatingGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userRating',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      userRatingLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userRating',
        value: value,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      userRatingBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userRating',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uuid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'uuid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'uuid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'uuid',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'uuid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'uuid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'uuid',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'uuid',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'uuid',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      uuidIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'uuid',
        value: '',
      ));
    });
  }
}

extension PresetCardIsarQueryObject
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QFilterCondition> {
  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition> notes(
      FilterQuery<PresetNotesIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'notes');
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      parameters(FilterQuery<CameraParamsIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'parameters');
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterFilterCondition>
      styleParams(FilterQuery<StyleParamsIsar> q) {
    return QueryBuilder.apply(this, (query) {
      return query.object(q, r'styleParams');
    });
  }
}

extension PresetCardIsarQueryLinks
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QFilterCondition> {}

extension PresetCardIsarQuerySortBy
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QSortBy> {
  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByLutFilePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lutFilePath', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByLutFilePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lutFilePath', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortBySampleImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sampleImagePath', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortBySampleImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sampleImagePath', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByThumbnailPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thumbnailPath', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByThumbnailPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thumbnailPath', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> sortByTypeIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'typeIndex', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByTypeIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'typeIndex', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByUserRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRating', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      sortByUserRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRating', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> sortByUuid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uuid', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> sortByUuidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uuid', Sort.desc);
    });
  }
}

extension PresetCardIsarQuerySortThenBy
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QSortThenBy> {
  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByLutFilePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lutFilePath', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByLutFilePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lutFilePath', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenBySampleImagePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sampleImagePath', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenBySampleImagePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sampleImagePath', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByThumbnailPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thumbnailPath', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByThumbnailPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'thumbnailPath', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByTypeIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'typeIndex', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByTypeIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'typeIndex', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByUserRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRating', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy>
      thenByUserRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'userRating', Sort.desc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByUuid() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uuid', Sort.asc);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QAfterSortBy> thenByUuidDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uuid', Sort.desc);
    });
  }
}

extension PresetCardIsarQueryWhereDistinct
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct> {
  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct> distinctByLutFilePath(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lutFilePath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct> distinctByName(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct>
      distinctBySampleImagePath({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sampleImagePath',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct> distinctByTags() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tags');
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct>
      distinctByThumbnailPath({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'thumbnailPath',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct>
      distinctByTypeIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'typeIndex');
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct>
      distinctByUserRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'userRating');
    });
  }

  QueryBuilder<PresetCardIsar, PresetCardIsar, QDistinct> distinctByUuid(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uuid', caseSensitive: caseSensitive);
    });
  }
}

extension PresetCardIsarQueryProperty
    on QueryBuilder<PresetCardIsar, PresetCardIsar, QQueryProperty> {
  QueryBuilder<PresetCardIsar, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<PresetCardIsar, DateTime, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<PresetCardIsar, String?, QQueryOperations>
      lutFilePathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lutFilePath');
    });
  }

  QueryBuilder<PresetCardIsar, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<PresetCardIsar, PresetNotesIsar?, QQueryOperations>
      notesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'notes');
    });
  }

  QueryBuilder<PresetCardIsar, CameraParamsIsar?, QQueryOperations>
      parametersProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'parameters');
    });
  }

  QueryBuilder<PresetCardIsar, String?, QQueryOperations>
      sampleImagePathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sampleImagePath');
    });
  }

  QueryBuilder<PresetCardIsar, StyleParamsIsar?, QQueryOperations>
      styleParamsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'styleParams');
    });
  }

  QueryBuilder<PresetCardIsar, List<String>, QQueryOperations> tagsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tags');
    });
  }

  QueryBuilder<PresetCardIsar, String?, QQueryOperations>
      thumbnailPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'thumbnailPath');
    });
  }

  QueryBuilder<PresetCardIsar, int, QQueryOperations> typeIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'typeIndex');
    });
  }

  QueryBuilder<PresetCardIsar, DateTime, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }

  QueryBuilder<PresetCardIsar, int?, QQueryOperations> userRatingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'userRating');
    });
  }

  QueryBuilder<PresetCardIsar, String, QQueryOperations> uuidProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uuid');
    });
  }
}

// **************************************************************************
// IsarEmbeddedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const CameraParamsIsarSchema = Schema(
  name: r'CameraParamsIsar',
  id: 1038883822092148831,
  properties: {
    r'aperture': PropertySchema(
      id: 0,
      name: r'aperture',
      type: IsarType.string,
    ),
    r'deviceModel': PropertySchema(
      id: 1,
      name: r'deviceModel',
      type: IsarType.string,
    ),
    r'exposureComp': PropertySchema(
      id: 2,
      name: r'exposureComp',
      type: IsarType.string,
    ),
    r'focalLength': PropertySchema(
      id: 3,
      name: r'focalLength',
      type: IsarType.string,
    ),
    r'focusMode': PropertySchema(
      id: 4,
      name: r'focusMode',
      type: IsarType.string,
    ),
    r'iso': PropertySchema(
      id: 5,
      name: r'iso',
      type: IsarType.long,
    ),
    r'shutterSpeed': PropertySchema(
      id: 6,
      name: r'shutterSpeed',
      type: IsarType.string,
    ),
    r'whiteBalance': PropertySchema(
      id: 7,
      name: r'whiteBalance',
      type: IsarType.long,
    )
  },
  estimateSize: _cameraParamsIsarEstimateSize,
  serialize: _cameraParamsIsarSerialize,
  deserialize: _cameraParamsIsarDeserialize,
  deserializeProp: _cameraParamsIsarDeserializeProp,
);

int _cameraParamsIsarEstimateSize(
  CameraParamsIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.aperture;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.deviceModel;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.exposureComp;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.focalLength;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.focusMode;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.shutterSpeed;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _cameraParamsIsarSerialize(
  CameraParamsIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.aperture);
  writer.writeString(offsets[1], object.deviceModel);
  writer.writeString(offsets[2], object.exposureComp);
  writer.writeString(offsets[3], object.focalLength);
  writer.writeString(offsets[4], object.focusMode);
  writer.writeLong(offsets[5], object.iso);
  writer.writeString(offsets[6], object.shutterSpeed);
  writer.writeLong(offsets[7], object.whiteBalance);
}

CameraParamsIsar _cameraParamsIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CameraParamsIsar(
    aperture: reader.readStringOrNull(offsets[0]),
    deviceModel: reader.readStringOrNull(offsets[1]),
    exposureComp: reader.readStringOrNull(offsets[2]),
    focalLength: reader.readStringOrNull(offsets[3]),
    focusMode: reader.readStringOrNull(offsets[4]),
    iso: reader.readLongOrNull(offsets[5]),
    shutterSpeed: reader.readStringOrNull(offsets[6]),
    whiteBalance: reader.readLongOrNull(offsets[7]),
  );
  return object;
}

P _cameraParamsIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readLongOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension CameraParamsIsarQueryFilter
    on QueryBuilder<CameraParamsIsar, CameraParamsIsar, QFilterCondition> {
  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'aperture',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'aperture',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'aperture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'aperture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'aperture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'aperture',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'aperture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'aperture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'aperture',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'aperture',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'aperture',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      apertureIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'aperture',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'deviceModel',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'deviceModel',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceModel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deviceModel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deviceModel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deviceModel',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deviceModel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deviceModel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deviceModel',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deviceModel',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceModel',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      deviceModelIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deviceModel',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'exposureComp',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'exposureComp',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exposureComp',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'exposureComp',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'exposureComp',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'exposureComp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'exposureComp',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'exposureComp',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'exposureComp',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'exposureComp',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'exposureComp',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      exposureCompIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'exposureComp',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'focalLength',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'focalLength',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'focalLength',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'focalLength',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'focalLength',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'focalLength',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'focalLength',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'focalLength',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'focalLength',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'focalLength',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'focalLength',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focalLengthIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'focalLength',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'focusMode',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'focusMode',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'focusMode',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'focusMode',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'focusMode',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'focusMode',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'focusMode',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'focusMode',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'focusMode',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'focusMode',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'focusMode',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      focusModeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'focusMode',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      isoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'iso',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      isoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'iso',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      isoEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'iso',
        value: value,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      isoGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'iso',
        value: value,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      isoLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'iso',
        value: value,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      isoBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'iso',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'shutterSpeed',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'shutterSpeed',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shutterSpeed',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'shutterSpeed',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'shutterSpeed',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'shutterSpeed',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'shutterSpeed',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'shutterSpeed',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'shutterSpeed',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'shutterSpeed',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'shutterSpeed',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      shutterSpeedIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'shutterSpeed',
        value: '',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      whiteBalanceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'whiteBalance',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      whiteBalanceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'whiteBalance',
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      whiteBalanceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'whiteBalance',
        value: value,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      whiteBalanceGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'whiteBalance',
        value: value,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      whiteBalanceLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'whiteBalance',
        value: value,
      ));
    });
  }

  QueryBuilder<CameraParamsIsar, CameraParamsIsar, QAfterFilterCondition>
      whiteBalanceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'whiteBalance',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension CameraParamsIsarQueryObject
    on QueryBuilder<CameraParamsIsar, CameraParamsIsar, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const PresetNotesIsarSchema = Schema(
  name: r'PresetNotesIsar',
  id: -3220011324895089639,
  properties: {
    r'accessories': PropertySchema(
      id: 0,
      name: r'accessories',
      type: IsarType.string,
    ),
    r'lighting': PropertySchema(
      id: 1,
      name: r'lighting',
      type: IsarType.string,
    ),
    r'location': PropertySchema(
      id: 2,
      name: r'location',
      type: IsarType.string,
    ),
    r'userNotes': PropertySchema(
      id: 3,
      name: r'userNotes',
      type: IsarType.string,
    ),
    r'weather': PropertySchema(
      id: 4,
      name: r'weather',
      type: IsarType.string,
    )
  },
  estimateSize: _presetNotesIsarEstimateSize,
  serialize: _presetNotesIsarSerialize,
  deserialize: _presetNotesIsarDeserialize,
  deserializeProp: _presetNotesIsarDeserializeProp,
);

int _presetNotesIsarEstimateSize(
  PresetNotesIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.accessories;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.lighting;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.location;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.userNotes;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.weather;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _presetNotesIsarSerialize(
  PresetNotesIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.accessories);
  writer.writeString(offsets[1], object.lighting);
  writer.writeString(offsets[2], object.location);
  writer.writeString(offsets[3], object.userNotes);
  writer.writeString(offsets[4], object.weather);
}

PresetNotesIsar _presetNotesIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = PresetNotesIsar(
    accessories: reader.readStringOrNull(offsets[0]),
    lighting: reader.readStringOrNull(offsets[1]),
    location: reader.readStringOrNull(offsets[2]),
    userNotes: reader.readStringOrNull(offsets[3]),
    weather: reader.readStringOrNull(offsets[4]),
  );
  return object;
}

P _presetNotesIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension PresetNotesIsarQueryFilter
    on QueryBuilder<PresetNotesIsar, PresetNotesIsar, QFilterCondition> {
  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'accessories',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'accessories',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'accessories',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'accessories',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'accessories',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'accessories',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'accessories',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'accessories',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'accessories',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'accessories',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'accessories',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      accessoriesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'accessories',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lighting',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lighting',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lighting',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lighting',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lighting',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lighting',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'lighting',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'lighting',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'lighting',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'lighting',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lighting',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      lightingIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'lighting',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'location',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'location',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'location',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'location',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'location',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'location',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'location',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'location',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'location',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'location',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'location',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      locationIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'location',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'userNotes',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'userNotes',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'userNotes',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'userNotes',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'userNotes',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'userNotes',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      userNotesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'userNotes',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'weather',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'weather',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weather',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'weather',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'weather',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'weather',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'weather',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'weather',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'weather',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'weather',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'weather',
        value: '',
      ));
    });
  }

  QueryBuilder<PresetNotesIsar, PresetNotesIsar, QAfterFilterCondition>
      weatherIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'weather',
        value: '',
      ));
    });
  }
}

extension PresetNotesIsarQueryObject
    on QueryBuilder<PresetNotesIsar, PresetNotesIsar, QFilterCondition> {}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

const StyleParamsIsarSchema = Schema(
  name: r'StyleParamsIsar',
  id: -4004245622109829238,
  properties: {
    r'colorTemp': PropertySchema(
      id: 0,
      name: r'colorTemp',
      type: IsarType.long,
    ),
    r'colorTone': PropertySchema(
      id: 1,
      name: r'colorTone',
      type: IsarType.long,
    ),
    r'texture': PropertySchema(
      id: 2,
      name: r'texture',
      type: IsarType.long,
    ),
    r'tone': PropertySchema(
      id: 3,
      name: r'tone',
      type: IsarType.long,
    ),
    r'vibrance': PropertySchema(
      id: 4,
      name: r'vibrance',
      type: IsarType.long,
    )
  },
  estimateSize: _styleParamsIsarEstimateSize,
  serialize: _styleParamsIsarSerialize,
  deserialize: _styleParamsIsarDeserialize,
  deserializeProp: _styleParamsIsarDeserializeProp,
);

int _styleParamsIsarEstimateSize(
  StyleParamsIsar object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _styleParamsIsarSerialize(
  StyleParamsIsar object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.colorTemp);
  writer.writeLong(offsets[1], object.colorTone);
  writer.writeLong(offsets[2], object.texture);
  writer.writeLong(offsets[3], object.tone);
  writer.writeLong(offsets[4], object.vibrance);
}

StyleParamsIsar _styleParamsIsarDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = StyleParamsIsar(
    colorTemp: reader.readLongOrNull(offsets[0]),
    colorTone: reader.readLongOrNull(offsets[1]),
    texture: reader.readLongOrNull(offsets[2]),
    tone: reader.readLongOrNull(offsets[3]),
    vibrance: reader.readLongOrNull(offsets[4]),
  );
  return object;
}

P _styleParamsIsarDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readLongOrNull(offset)) as P;
    case 4:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

extension StyleParamsIsarQueryFilter
    on QueryBuilder<StyleParamsIsar, StyleParamsIsar, QFilterCondition> {
  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorTempIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'colorTemp',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorTempIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'colorTemp',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorTempEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'colorTemp',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorTempGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'colorTemp',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorTempLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'colorTemp',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorTempBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'colorTemp',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorToneIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'colorTone',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorToneIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'colorTone',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorToneEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'colorTone',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorToneGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'colorTone',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorToneLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'colorTone',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      colorToneBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'colorTone',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      textureIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'texture',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      textureIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'texture',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      textureEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'texture',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      textureGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'texture',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      textureLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'texture',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      textureBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'texture',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      toneIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'tone',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      toneIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'tone',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      toneEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'tone',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      toneGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'tone',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      toneLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'tone',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      toneBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'tone',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      vibranceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'vibrance',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      vibranceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'vibrance',
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      vibranceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'vibrance',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      vibranceGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'vibrance',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      vibranceLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'vibrance',
        value: value,
      ));
    });
  }

  QueryBuilder<StyleParamsIsar, StyleParamsIsar, QAfterFilterCondition>
      vibranceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'vibrance',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension StyleParamsIsarQueryObject
    on QueryBuilder<StyleParamsIsar, StyleParamsIsar, QFilterCondition> {}
