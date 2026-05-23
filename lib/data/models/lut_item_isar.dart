import 'package:camera_param_carrier/domain/models/lut_item.dart';
import 'package:isar/isar.dart';

part 'lut_item_isar.g.dart';

@collection
class LutItemIsar {
  LutItemIsar();

  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String uuid;

  late String name;

  String? author;

  String? description;

  String? suitableScenarios;

  late String cubeFilePath;

  String? previewPath;

  String? thumbnailPath;

  late int lutSize;

  late String category;

  List<String> tags = [];

  bool isFavorite = false;

  late String sourceType;

  late DateTime createdAt;

  late DateTime updatedAt;
}

extension LutItemIsarX on LutItemIsar {
  LutItem toDomain() => LutItem(
        id: id,
        uuid: uuid,
        name: name,
        author: author,
        description: description,
        suitableScenarios: suitableScenarios,
        cubeFilePath: cubeFilePath,
        previewPath: previewPath,
        thumbnailPath: thumbnailPath,
        lutSize: lutSize,
        category: category,
        tags: tags,
        isFavorite: isFavorite,
        sourceType: sourceType,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  static LutItemIsar fromDomain(LutItem item) => LutItemIsar()
    ..id = item.id
    ..uuid = item.uuid
    ..name = item.name
    ..author = item.author
    ..description = item.description
    ..suitableScenarios = item.suitableScenarios
    ..cubeFilePath = item.cubeFilePath
    ..previewPath = item.previewPath
    ..thumbnailPath = item.thumbnailPath
    ..lutSize = item.lutSize
    ..category = item.category
    ..tags = item.tags
    ..isFavorite = item.isFavorite
    ..sourceType = item.sourceType
    ..createdAt = item.createdAt
    ..updatedAt = item.updatedAt;
}
