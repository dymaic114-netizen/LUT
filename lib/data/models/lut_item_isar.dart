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

  late String cubeFilePath;

  String? previewPath;

  late int lutSize;

  late String category;

  List<String> tags = [];

  bool isFavorite = false;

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
        cubeFilePath: cubeFilePath,
        previewPath: previewPath,
        lutSize: lutSize,
        category: category,
        tags: tags,
        isFavorite: isFavorite,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  static LutItemIsar fromDomain(LutItem item) => LutItemIsar()
    ..id = item.id
    ..uuid = item.uuid
    ..name = item.name
    ..author = item.author
    ..description = item.description
    ..cubeFilePath = item.cubeFilePath
    ..previewPath = item.previewPath
    ..lutSize = item.lutSize
    ..category = item.category
    ..tags = item.tags
    ..isFavorite = item.isFavorite
    ..createdAt = item.createdAt
    ..updatedAt = item.updatedAt;
}
