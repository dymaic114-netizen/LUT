import 'package:camera_param_carrier/domain/models/camera_params.dart';

// MVP: 接口直接使用 domain/models 中的纯 Dart 模型（CameraParams），
// 未做 Domain-Data 模型隔离。若未来迁移数据库，需同步修改此接口及所有调用方。
abstract class ExifRepository {
  Future<CameraParams> parseExif(String filePath);
}
