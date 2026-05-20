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
    required this.createdAt,
    required this.updatedAt,
    this.author,
    this.description,
    this.previewPath,
  });

  static const _unset = Object();

  final int id;
  final String uuid;
  final String name;
  final String? author;
  final String? description;
  final String cubeFilePath;
  final String? previewPath;
  final int lutSize;
  final String category;
  final List<String> tags;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  LutItem copyWith({
    int? id,
    String? uuid,
    String? name,
    Object? author = _unset,
    Object? description = _unset,
    String? cubeFilePath,
    Object? previewPath = _unset,
    int? lutSize,
    String? category,
    List<String>? tags,
    bool? isFavorite,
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
        cubeFilePath: cubeFilePath ?? this.cubeFilePath,
        previewPath:
            previewPath == _unset ? this.previewPath : previewPath as String?,
        lutSize: lutSize ?? this.lutSize,
        category: category ?? this.category,
        tags: tags ?? this.tags,
        isFavorite: isFavorite ?? this.isFavorite,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
