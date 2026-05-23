class ZipPreviewEntry {
  ZipPreviewEntry({
    required this.fileName,
    required this.archivePath,
    required this.inferredCategory,
    String? userCategory,
    this.selected = true,
  }) : userCategory = userCategory ?? inferredCategory;

  final String fileName;
  final String archivePath;
  final String inferredCategory;
  String userCategory;
  bool selected;

  ZipPreviewEntry copyWith({
    String? fileName,
    String? archivePath,
    String? inferredCategory,
    String? userCategory,
    bool? selected,
  }) =>
      ZipPreviewEntry(
        fileName: fileName ?? this.fileName,
        archivePath: archivePath ?? this.archivePath,
        inferredCategory: inferredCategory ?? this.inferredCategory,
        userCategory: userCategory ?? this.userCategory,
        selected: selected ?? this.selected,
      );
}
