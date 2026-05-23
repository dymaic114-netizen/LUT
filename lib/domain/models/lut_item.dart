class LutItem {
  LutItem({
    required this.id,
    required this.uuid,
    required this.name,
    required this.cubeFilePath,
    required this.lutSize,
    required this.category,
    required this.tags,
    required this.isFavorite,
    required this.sourceType,
    required this.createdAt,
    required this.updatedAt,
    this.author,
    this.description,
    this.suitableScenarios,
    this.previewPath,
    this.thumbnailPath,
  });

  static const _unset = Object();

  final int id;
  final String uuid;
  final String name;
  final String? author;
  final String? description;
  final String? suitableScenarios;
  final String cubeFilePath;
  final String? previewPath;
  final String? thumbnailPath;
  final int lutSize;
  final String category;
  final List<String> tags;
  final bool isFavorite;
  final String sourceType;
  final DateTime createdAt;
  final DateTime updatedAt;

  LutItem copyWith({
    int? id,
    String? uuid,
    String? name,
    Object? author = _unset,
    Object? description = _unset,
    Object? suitableScenarios = _unset,
    String? cubeFilePath,
    Object? previewPath = _unset,
    Object? thumbnailPath = _unset,
    int? lutSize,
    String? category,
    List<String>? tags,
    bool? isFavorite,
    String? sourceType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      LutItem(
        id: id ?? this.id,
        uuid: uuid ?? this.uuid,
        name: name ?? this.name,
        author: author == _unset ? this.author : author as String?,
        description:
            description == _unset ? this.description : description as String?,
        suitableScenarios: suitableScenarios == _unset
            ? this.suitableScenarios
            : suitableScenarios as String?,
        cubeFilePath: cubeFilePath ?? this.cubeFilePath,
        previewPath:
            previewPath == _unset ? this.previewPath : previewPath as String?,
        thumbnailPath: thumbnailPath == _unset
            ? this.thumbnailPath
            : thumbnailPath as String?,
        lutSize: lutSize ?? this.lutSize,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        isFavorite: isFavorite ?? this.isFavorite,
        sourceType: sourceType ?? this.sourceType,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
