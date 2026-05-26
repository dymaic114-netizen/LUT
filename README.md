# LUT Library

开源 LUT 滤镜管理工具 — 导入、预览、管理、导出你的 .cube 文件。

## 功能

- **LUT 导入** — 支持 .cube 单文件导入和 .zip 批量导入，ZIP 自动按文件夹/文件名推断分类
- **实时预览** — GPU Fragment Shader 渲染 LUT 3D 纹理效果，Before/After 滑动对比
- **滤镜管理** — 收藏置顶、网格/列表视图切换、分类分组折叠、全选与批量改分类
- **信息编辑** — 自定义 LUT 名称、适合使用场景描述
- **导出分享** — 导出 .cube 原文件、导出渲染后图片、批量导出为 ZIP
- **小米 SU7 设计语言** — 深黑背景、暖白文字、橙色强调、DM Sans 字体、无边框极简界面

## 技术栈

- Flutter 3.x + Dart
- Riverpod (code generation) 状态管理
- Isar 本地数据库
- GoRouter 路由
- Fragment Shader (GLSL) GPU LUT 渲染
- google_fonts 字体

## 开始

```bash
flutter pub get
flutter run
```

构建 Release APK：

```bash
flutter build apk --release
```

## 项目结构

```
lib/
  app.dart                          # 主题与路由
  main.dart                         # 入口
  application/providers/            # Riverpod providers
  core/constants/                   # 常量（参考图等）
  core/utils/                       # 工具类（ZIP分类解析等）
  data/
    datasources/                    # Isar 数据源
    models/                         # Isar 数据模型
    repositories/                   # Repository 实现
    services/                       # LUT解析、渲染、导出服务
  domain/
    models/                         # 领域模型
    repositories/                   # Repository 接口
  presentation/
    pages/lut/                      # 首页、预览页、ZIP导入页
    pages/settings/                 # 设置页
    widgets/                        # Before/After 滑块等通用组件
shaders/
  lut_preview.frag                  # LUT 3D纹理渲染 shader
```

## License

MIT
