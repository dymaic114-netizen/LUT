enum ExportStage {
  decode,
  render,
  save,
  zip,
}

sealed class AppFailure {
  const AppFailure();

  String get userMessage;

  @override
  String toString();
}

class DatabaseFailure extends AppFailure {
  const DatabaseFailure(this.operation, this.originalError);

  final String operation;
  final Object originalError;

  @override
  String get userMessage => '数据库操作失败，请重试';

  @override
  String toString() =>
      'DatabaseFailure(operation: $operation, originalError: $originalError)';
}

class ExifParseFailure extends AppFailure {
  const ExifParseFailure(this.filePath, this.reason);

  final String filePath;
  final String reason;

  @override
  String get userMessage => '无法解析照片参数：$reason';

  @override
  String toString() =>
      'ExifParseFailure(filePath: $filePath, reason: $reason)';
}

class ExportFailure extends AppFailure {
  const ExportFailure(this.stage, this.detail);

  final ExportStage stage;
  final String detail;

  @override
  String get userMessage => switch (stage) {
        ExportStage.decode => '数据解码失败：$detail',
        ExportStage.render => '渲染失败：$detail',
        ExportStage.save => '文件保存失败：$detail',
        ExportStage.zip => '打包失败：$detail',
      };

  @override
  String toString() => 'ExportFailure(stage: $stage, detail: $detail)';
}

class FileOperationFailure extends AppFailure {
  const FileOperationFailure(this.operation, this.path, this.reason);

  final String operation;
  final String path;
  final String reason;

  @override
  String get userMessage => '文件操作失败：$reason';

  @override
  String toString() =>
      'FileOperationFailure(operation: $operation, path: $path, reason: $reason)';
}

class XiaomiCompatFailure extends AppFailure {
  const XiaomiCompatFailure(this.deviceModel, this.schemaVersion);

  final String deviceModel;
  final String schemaVersion;

  @override
  String get userMessage =>
      '当前机型 $deviceModel 不支持此预设格式（版本 $schemaVersion）';

  @override
  String toString() =>
      'XiaomiCompatFailure(deviceModel: $deviceModel, schemaVersion: $schemaVersion)';
}
