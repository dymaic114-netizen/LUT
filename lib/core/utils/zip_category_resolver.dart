class ZipCategoryResolver {
  static final _separator = RegExp(r'[_\-\s]+');

  /// 从 ZIP 内路径推断分类
  /// 优先级：文件夹名 > 文件名前缀 > "未分类"
  static String resolve(String archivePath) {
    final parts = archivePath.split('/');
    final fileName = parts.last;

    // 1. 取第一个非根层级文件夹
    if (parts.length > 1) {
      for (int i = 0; i < parts.length - 1; i++) {
        final folder = parts[i].trim();
        if (folder.isNotEmpty) return _capitalize(folder);
      }
    }

    // 2. 文件名前缀
    final baseName = fileName.replaceAll(RegExp(r'\.cube$', caseSensitive: false), '');
    if (_separator.hasMatch(baseName)) {
      final prefix = baseName.split(_separator).first.trim();
      if (prefix.isNotEmpty) return _capitalize(prefix);
    }

    // 3. 无法推断
    return '未分类';
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
