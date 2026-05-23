<div align="center">

<h1>🎬 Camera Param Carrier</h1>

**摄影参数搬运工** — 跨平台摄影参数管理与 LUT 预览工具

[![Flutter](https://img.shields.io/badge/Flutter-3.24.5-02569B?style=flat&logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-≥3.3.0-0175C2?style=flat&logo=dart)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat&logo=android)](https://developer.android.com)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat)](LICENSE)

</div>

---

## 📸 What is this?

Camera Param Carrier 是一款面向手机摄影爱好者的开源工具，核心使命是让摄影参数的提取、管理和复用变得毫不费力。

我们在做一件市面上没人做的事：把 **LUT 调色文件 + 手机拍摄参数建议 + 修图微调教程** 打包成「电影感速成包」，让小白从按下快门到发朋友圈，全链路出片。

## ✨ Core Features

### MVP (Current)

| Feature | Description |
|---------|-------------|
| 🎨 **LUT Library** | 导入、管理、预览 `.cube` 3D LUT 文件 |
| 📦 **ZIP Batch Import** | 一键导入 ZIP 打包的 LUT 集合，自动解析分类 |
| 👁️ **Realtime LUT Preview** | Fragment Shader 实时渲染 LUT 效果到参考图 |
| ↔️ **Before/After Slider** | 拖动对比原图与 LUT 效果 |
| 🗂️ **Category & Tags** | 按风格分类、自定义标签、收藏管理 |
| 📤 **LUT Export** | 一键导出 `.cube` 文件到第三方编辑软件 |

### Roadmap

| Phase | Feature | Status |
|-------|---------|--------|
| Phase 1 | EXIF 参数提取 + 预设 CRUD + 标签管理 | 🔜 Next |
| Phase 1 | 🎬 电影感速成包 (参数 + LUT + 教程) | 📋 Planned |
| Phase 2 | 小米预设包深度适配 (文件名编码映射 + ZIP) | 📋 Planned |
| Phase 3 | LUT 实时相机预览 + 引导式修图 | 📋 Planned |

## 🏗️ Architecture

严格四层架构，依赖方向单向流动：

```
Presentation (Widget + ConsumerWidget)
       ↓
Application (Riverpod AsyncNotifier + Family)
       ↓
Domain (abstract Repository + Models + AppFailure)
       ↑
Data (Repository Impl + Isar + native_exif + MethodChannel)
```

**关键约束**：
- Presentation / Application 禁止直接依赖 Data 层，必须通过 Domain 接口
- Domain 层禁止导入 Isar、flutter_riverpod 等 Framework 包
- 去掉 UseCase 层，Provider 直接调用 Repository 接口

## 📁 Project Structure

```
lib/
├── main.dart                          # App 初始化（Isar → 清理 → 错误处理 → runApp）
├── app.dart                           # 主题 + 路由 (Xiaomi SU7 设计DNA)
├── core/
│   ├── constants/                     # 常量 & 参考图
│   ├── extensions/                    # Dart 扩展方法
│   ├── theme/                         # 主题配置
│   ├── utils/                         # 工具类 (文件清理/ZIP解析)
│   └── failures/                      # sealed class 错误体系
├── domain/
│   ├── models/                        # 纯 Dart 数据模型
│   └── repositories/                  # abstract Repository 接口
├── data/
│   ├── models/                        # Isar @collection + @embedded
│   ├── datasources/                   # 数据源 (Isar/File)
│   ├── repositories/                  # Repository 实现
│   └── services/                      # 业务服务 (LUT解析/渲染/导出)
├── application/
│   └── providers/                     # Riverpod Providers (@riverpod)
├── presentation/
│   ├── pages/                         # 页面 (LUT库/预览/导入/设置)
│   └── widgets/                       # 通用组件 (BeforeAfterSlider等)
├── platform/                          # MethodChannel 桥接
└── shaders/                           # Fragment Shaders
shaders/
└── lut_preview.frag                   # LUT 3D 查找表 Shader
```

## 🛠️ Tech Stack

| Layer | Technology |
|-------|-----------|
| UI | Flutter 3.24.5 + Material Design |
| State | Riverpod 2.6 (code generation) |
| Routing | go_router 14.x |
| Database | Isar 3.1 (embedded NoSQL) |
| LUT Render | Fragment Shader (sRGB 直接查找) |
| Image | image_picker + path_provider |
| Export | share_plus + archive |
| Theme | Xiaomi SU7 Design DNA (Ultra-minimalist) |

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.24.5+
- Dart SDK ≥3.3.0
- Android SDK (minSdkVersion 26)
- Isar CLI (for code generation)

### Install

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/camera_param_carrier.git
cd camera_param_carrier

# Install dependencies
flutter pub get

# Generate Isar schemas & Riverpod providers
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

### Build

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Analyze
flutter analyze
```

## 📐 Design Philosophy

### Xiaomi SU7 Design DNA

整个 UI 采用极简高端汽车美学设计语言：

- **Deep Blacks** (`#0D0D0D`) — 主背景
- **Warm Whites** (`#FAFAF5`) — 主文字
- **Gunmetal Silver** (`#8E8E93`) — 次要文字
- **Singular Orange Accent** (`#FF6B00`) — 唯一强调色
- **Depth through elevation only** — 无边框、无分割线，仅通过层级表达深度

### Isolate 并发规则

| 操作 | 线程 | 原因 |
|------|------|------|
| EXIF 解析 | 主线程 | Platform Channel 绑定主线程 |
| 图片字节读取 | Isolate | 纯 I/O |
| LUT .cube 解析 | Isolate | CPU 密集 |
| 缩略图解码 | 主线程 | instantiateImageCodec |
| Shader 渲染 | 主线程 | GPU 资源 |

**绝对禁止**：在 Isolate 中传递 `ui.Image`、调用 Platform Channel、使用 `native_exif`

## 🧪 Testing

```bash
# Unit tests
flutter test test/unit/

# Widget tests
flutter test test/widget/

# Integration tests
flutter test integration_test/

# All tests with coverage
flutter test --coverage
```

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

<div align="center">

**Three steps to cinematic: Shoot → Grade → Learn**

Made with ❤️ for mobile photographers

</div>
