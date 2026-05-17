# 摄影参数搬运工 — 项目上下文规则

## 项目概述

- **项目名**：camera_param_carrier（摄影参数搬运工）
- **定位**：跨平台摄影参数管理与预设工具，核心流程：上游提取 → 中游处理 → 下游输出
- **目标平台**：Android (minSdkVersion 26)
- **技术栈**：Flutter 3.24.5 + Dart >=3.3.0 + Isar 3.1 + Riverpod 2.6 + go_router 14.x
- **技术方案文档**：`/Users/acmilan/Desktop/camera/技术实现方案文档.md`（v1.5）

## 架构约束

### 四层架构（严格遵守依赖方向）

```
Presentation → Application(Provider) → Domain(abstract接口+模型+错误体系) ← Data(实现)
```

- **Presentation**：Flutter Widget + Riverpod ConsumerWidget，仅负责 UI 和用户交互
- **Application**：Riverpod AsyncNotifier + Family（代码生成），编排业务逻辑，**直接调用 Domain Repository 接口**，不设 UseCase 层
- **Domain**：abstract class Repository 接口 + sealed class 错误体系 + 数据模型，不依赖任何外部包
- **Data**：Repository 接口实现 + Isar + native_exif + MethodChannel + dart:io

**关键规则**：
- Presentation / Application 层**禁止直接依赖 Data 层**，必须通过 Domain 接口
- Domain 层**禁止导入** Isar、flutter_riverpod 等 Framework 包
- **去掉 UseCase 层**，Provider 直接调用 Repository 接口
- `PresetCard` 是 Domain-Data 共享模型（Isar `@collection` 类），MVP 阶段接受此耦合
- `build()` 中用 `ref.watch()`，事件方法中用 `ref.read()`

### 目录结构（精确到文件）

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── extensions/
│   ├── theme/
│   ├── utils/
│   │   ├── shutter_speed_formatter.dart
│   │   ├── pixel_ratio_calculator.dart
│   │   └── file_cleanup_service.dart
│   └── failures/
│       └── app_failure.dart
├── domain/
│   ├── models/
│   │   ├── preset_type.dart
│   │   ├── camera_params.dart
│   │   ├── style_params.dart
│   │   ├── preset_notes.dart
│   │   └── preset_card.dart
│   └── repositories/
│       ├── preset_repository.dart
│       └── exif_repository.dart
├── data/
│   ├── models/
│   │   └── preset_card_isar.dart
│   ├── datasources/
│   │   ├── isar_datasource.dart
│   │   └── file_datasource.dart
│   └── repositories/
│       ├── preset_repository_impl.dart
│       └── exif_repository_impl.dart
├── application/
│   └── providers/
│       ├── preset_provider.dart
│       ├── preset_filter_provider.dart
│       ├── exif_provider.dart
│       └── export_provider.dart
├── presentation/
│   ├── pages/
│   │   ├── home/
│   │   ├── extract/
│   │   ├── preset_detail/
│   │   ├── preset_edit/
│   │   └── export/
│   ├── widgets/
│   │   ├── preset_card_widget.dart
│   │   ├── param_grid.dart
│   │   └── tag_chip.dart
│   └── templates/
│       ├── template_base.dart
│       ├── pure_white_template.dart
│       ├── dark_template.dart
│       └── retro_template.dart
├── platform/
│   ├── exif_bridge.dart
│   └── memory_bridge.dart
└── shaders/
    └── lut_preview.frag
```

## Isolate 并发规则（致命约束）

| 操作 | 线程 | 原因 |
|------|------|------|
| EXIF 解析 (native_exif / ExifInterface) | **主线程** | Platform Channel 绑定主线程，<50ms 不阻塞 UI |
| 图片文件字节读取 (File.readAsBytes) | **Isolate** | 纯 I/O，可安全后台执行 |
| 图片解码 (instantiateImageCodec) | **主线程** | 涉及 GPU 资源 |
| ui.Image 使用 | **主线程** | 包含 GPU 原生句柄，不可跨 Isolate |
| LUT .cube 文件解析循环 | **Isolate** | CPU 密集操作，放入 compute() |
| 缩略图字节读取 | **Isolate** | 纯 I/O |
| 缩略图解码生成 | **主线程** | instantiateImageCodec 必须 主线程 |

**绝对禁止**：
- 在 Isolate 中传递 `ui.Image`（只传字节 Uint8List）
- 在 Isolate 中调用 Platform Channel
- 在 Isolate 中使用 `native_exif`

## Riverpod 状态管理规则

### ref.watch vs ref.read

| 位置 | 使用 | 原因 |
|------|------|------|
| `build()` 方法内 | `ref.watch` | 建立监听关系，依赖变化时自动重建 |
| 事件处理方法内 (如 updateCard) | `ref.read` | 一次性读取，不需要监听变化 |

### copyWith 语义

- 可清空字段使用 **sentinel 对象**模式，禁止 `null ?? this.field` 陷阱
- 示例：`PresetFilterState.copyWith(typeFilter: null)` 必须能清除筛选

### 代码生成

- Riverpod Provider 使用 `riverpod_generator` 代码生成（`@riverpod` 注解）
- `@embedded` 类**不使用 freezed**，手写 `toMap()` / `fromMap()`

## 数据模型规则

### PresetCard (Isar @collection)

- `Id id = Isar.autoIncrement` — 内部索引
- `String uuid` — 业务层唯一标识，带 `@Index(unique: true, replace: true)`
- `CameraParams` / `StyleParams` / `PresetNotes` — `@embedded` 嵌套对象
- `@embedded` 类**手写** `toMap()` / `fromMap()`，不使用 freezed、json_serializable 或 isar_generator
- 单预设标签上限 10 个，保存时自动 `trim()` + 去重

### 文件路径规则

- `image_picker` 返回路径**必须复制到 App 私有目录**后再存储（Android 临时路径会失效）
- 编辑模式下更换图片**必须复用原有 UUID**（`pickAndCopyImage(existingUuid:)`），否则旧文件无法追踪清理
- 样张存储：`presets/samples/{uuid}_sample.jpg`
- 缩略图存储：`presets/thumbnails/{uuid}_thumb.png`（PNG 格式，非 JPEG）
- 缩略图规格：256×256，PNG 格式
- 删除/更新预设时**必须同步清理**关联的样张和缩略图文件
- 样张路径变更时**必须强制重新生成缩略图**，并清理旧缩略图

### Isar 迁移策略

- **只增不删**字段：新版本可添加新字段（默认值），不删除已有字段
- **不改字段类型**：字段类型一旦确定不可更改，需要时新增字段替代
- JSON 备份兜底：迁移出错时用户可通过备份恢复

## 数据查询规则

- `queryPresets` **必须同时处理 type 和 tags 参数**
- tags 过滤使用 `tagsElementEqualTo` 遍历组合
- type 和 tags 同时存在时使用 AND 组合

## 备份策略

- **轻量备份**：仅元数据 JSON
- **完整备份**：JSON + 样张/缩略图文件打包为 ZIP（使用 `archive` 包）
- 导入时需处理 JSON 文件和 ZIP 文件两种格式
- `ZipEncoder().encode()` 返回值**必须判空**（null/empty → 抛出 ExportFailure）
- 枚举反序列化**禁止使用** `values.byName()`（数据异常会崩溃），**使用** `values.asNameMap()[key] ?? defaultValue`

## 错误处理

- 使用 `sealed class AppFailure` 体系
- 子类：`ExifParseFailure`、`DatabaseFailure`、`ExportFailure`、`XiaomiCompatFailure`
- 不使用 Exception 传递业务错误，使用 AppFailure + Either 或 AsyncValue
- **所有外部调用必须 try-catch**，统一转为 AppFailure

## Shader 规则 (Phase 3)

- LUT 查找**直接在 sRGB 空间进行**，不做 gamma 转换（大多数 LUT 在 sRGB 空间设计）
- LUT size **必须为完全平方数**（如 8、64、256），非完全平方数 (32、128) 在解析层抛出 ArgumentError
- 使用 `uniform float uLutSize` 动态传入 LUT 尺寸，禁止硬编码
- LUT 解析 CPU 密集操作放入 `compute()`

## 长图导出规则

- `RepaintBoundary.toImage()` **必须等待渲染完成**：先 `await WidgetsBinding.instance.endOfFrame`，再检查 `boundary.hasSize`
- 长图最大高度 4096px，超过自动分页
- `pixelRatio` 动态计算（根据内容高度调整）
- 图片解码使用 `targetWidth` 降采样
- 渲染完立即 `image.dispose()`

## App 初始化顺序（严格遵守）

```
1. WidgetsFlutterBinding.ensureInitialized()    — Flutter 引擎初始化
2. Isar.open() / Isar.getInstance()             — 数据库打开
3. FileCleanupService.cleanupTempFiles()         — 临时文件清理
4. FlutterError.onError 设置                     — 错误日志（MVP）/ Crashlytics（Phase 1.5）
5. runApp(App())                                 — 启动 UI
```

## 工程规范

### 代码质量

- 运行 `flutter analyze` 确保无问题
- 使用 `analysis_options.yaml` 中的自定义 lint 规则
- 生成的代码 `*.g.dart`、`*.freezed.dart` 排除在分析之外
- 代码中**不添加注释**（除非用户明确要求）

### 性能基准

| 指标 | 目标 | 测量命令 |
|------|------|---------|
| 冷启动 | < 2s | `adb shell am start -W com.cameraparam.camera_param_carrier/.MainActivity` |
| 列表滚动帧率 | ≥ 55fps | `adb shell dumpsys gfxinfo com.cameraparam.camera_param_carrier` |
| EXIF 解析 | < 100ms | Stopwatch 计时 |
| 长图导出 (10张) | < 5s | Stopwatch 计时 |
| 内存峰值 | < 200MB | `adb shell dumpsys meminfo com.cameraparam.camera_param_carrier` |

### 崩溃监控

- **MVP 阶段**：使用 `FlutterError.onError` + `debugPrint` 本地日志打印，**不引入** Firebase Crashlytics
- **Phase 1.5**：接入 Crashlytics，必须在 `ensureInitialized()` 之后、`runApp()` 之前初始化

### 临时文件清理

- App 启动时自动清理超过 24 小时的临时文件
- 不清理 Isar 数据库和用户预设数据

## EXIF 解析策略

三层解析（全部在主线程）：
1. `native_exif` 主路径
2. 失败 → 检查格式：JPEG/TIFF 用 MethodChannel ExifInterface 兜底
3. HEIC/RAW → 直接标记"无 EXIF"

## 小米预设包 (Phase 2)

- ZIP 命名：`{Type}_{author}_{timestamp}_{displayName}.zip`
- **数据载体为空文件名**：ZIP 内所有文件均为 0 字节，参数编码在 `p_pref_{key}_{value}` 文件名中
- **无 XML 文件**：与早期文档假设不同
- **版本标识**：`v_2` = Style，`v_3` = Manual
- **快门单位为纳秒**（int），需通过 `XiaomiShutterConverter` 转换
- **Style 参数非 Style 专属**：Manual 类型 (v_3) 同时包含相机参数和 Style 参数
- Style 参数范围：-100 ~ +100（tone/colorTemp/colorTone/vibrance/texture）
- `Manual_` / `Style_` 前缀不可删除
- 浮点数保留 1 位小数（aperture/exposureValue/zoomRetain）
- 必选字段无值时使用安全默认值
- 未知键安全忽略（`XiaomiPrefKey` 枚举白名单）

## 开发阶段

| Phase | 内容 | 状态 |
|-------|------|------|
| Phase 1 | MVP：EXIF 解析 + 预设 CRUD + 标签管理 + 参数复制 + 长图导出 | 当前 |
| Phase 1.5 | 稳定化：Crashlytics 接入 + 性能优化 | 待定 |
| Phase 2 | 小米深度适配：文件名编码映射 + ZIP 打包 + 一键导入 | 待定 |
| Phase 3 | 体验优化：LUT 渲染预览 + 更多模板 + 引导 | 待定 |
