# 小米预设包格式分析

## 1. ZIP 文件命名规范

```
{Type}_{author}_{timestamp}_{displayName}.zip
```

| 字段 | 说明 | 示例 |
|------|------|------|
| Type | 预设类型 | `Style_`（风格）或 `Manual_`（参数） |
| author | 作者标识 | `lin`、`official_2` |
| timestamp | 创建时间戳（毫秒） | `1704957679226` |
| displayName | 显示名称 | `夜景人像`、`富士预设` |

**示例**：
- `Style_lin_1704957679226_夜景人像.zip` — 风格预设，作者 lin
- `Manual_official_2_富士预设.zip` — 参数预设，官方

**命名约束**：
- `Manual_` / `Style_` 前缀不可删除
- displayName 支持中文字符

---

## 2. ZIP 内部结构

```
ZIP 根目录/
├── t                              # 标题占位符（空文件）
├── ac                             # 作者占位符（空文件）
├── v_2 / v_3                      # 版本号（v_2 = Style, v_3 = Manual）
├── p_pref_{key}_{value}           # 参数键值对（空文件）
└── ...
```

**关键特点**：
- **所有文件内容为空（0 字节）**
- **数据编码在文件名中**：`p_pref_{key}_{value}`
- **无 XML 文件**：与早期文档描述不同，实际格式为空文件名编码

---

## 3. 版本号含义

| 版本文件 | 预设类型 | 说明 |
|---------|---------|------|
| `v_2` | Style（风格预设） | 仅包含风格参数 |
| `v_3` | Manual（参数预设） | 包含曝光参数 + 风格参数 |

---

## 4. 参数键名映射表

### 4.1 Manual（参数预设）专用键

| 键名 | 含义 | 示例值 | 数据类型 |
|------|------|--------|----------|
| `p_pref_qc_camera_iso_key` | ISO 感光度 | `500` | int |
| `p_pref_qc_camera_exposuretime_key` | 快门时间 | `5000000` | int（纳秒） |
| `p_pref_camera_pro_aperture_key` | 光圈 | `2.0` | double |
| `p_pref_qc_camera_pro_exposure_value_key` | 曝光补偿 | `-0.7` | double |
| `p_pref_camera_whitebalance_key_new` | 白平衡 | `4800` | int（K） |
| `p_pref_focus_position_key` | 对焦位置 | `1000` | int（0-1000） |
| `p_pref_camera_autoexposure_key` | 自动曝光开关 | `1` | int（0/1） |
| `p_pref_camera_cv_type_key` | CV 类型 | `0` | int |
| `p_pref_camera_manually_lens_` | 镜头类型 | `Standalone` | string |
| `p_pref_camera_zoom_retain_key` | 变焦倍数 | `5.0` | double |

### 4.2 Style（风格预设）专用键

| 键名 | 含义 | 示例值 | 范围 |
|------|------|--------|------|
| `p_pref_qc_camera_style_tone_key` | 色调 | `-29` | -100 ~ +100 |
| `p_pref_qc_camera_style_color_temp_key` | 色温偏移 | `26` | -100 ~ +100 |
| `p_pref_qc_camera_style_color_tone_key` | 色调风格 | `0` | -100 ~ +100 |
| `p_pref_qc_camera_style_vibrance_key` | 自然饱和度 | `19` | -100 ~ +100 |
| `p_pref_qc_camera_style_texture_key` | 纹理 | `33` | -100 ~ +100 |

### 4.3 共有键（两种类型都可能出现）

| 键名 | 含义 | 说明 |
|------|------|------|
| `t` | 标题占位符 | 空文件，标题在 ZIP 文件名中 |
| `ac` | 作者占位符 | 空文件，作者在 ZIP 文件名中 |
| `v_2` / `v_3` | 版本标识 | 区分预设类型 |

---

## 5. 数据类型转换规则

### 5.1 快门时间转换

```dart
/// 纳秒 → 分数字符串
String formatShutterSpeed(int nanoseconds) {
  if (nanoseconds <= 0) return '0';
  final seconds = nanoseconds / 1_000_000_000;
  if (seconds < 1) {
    final denominator = (1 / seconds).round();
    return '1/$denominator';
  }
  return seconds.round().toString();
}
```

| 纳秒值 | 秒 | 快门速度 |
|--------|-----|---------|
| 5000000 | 0.005 | 1/200 |
| 10000000 | 0.01 | 1/100 |
| 40000000 | 0.04 | 1/25 |
| 500000000 | 0.5 | 1/2 |
| 1000000000 | 1.0 | 1 |
| 30000000000 | 30.0 | 30 |

### 5.2 曝光补偿转换

```dart
/// 曝光补偿值格式化
String formatExposureValue(double ev) {
  if (ev > 0) return '+${ev.toStringAsFixed(1)}';
  return ev.toStringAsFixed(1);
}
```

### 5.3 镜头类型映射

| 小米值 | 含义 |
|--------|------|
| `Standalone` | 独立镜头（主摄） |
| `wide` | 广角镜头 |
| `tele` | 长焦镜头 |
| `macro` | 微距镜头 |

---

## 6. 与项目 CameraParams 映射

| 小米键 | CameraParams 字段 | 转换规则 |
|--------|-------------------|----------|
| `p_pref_qc_camera_iso_key` | `iso` | 直接使用 |
| `p_pref_qc_camera_exposuretime_key` | `shutterSpeed` | 纳秒 → 分数 |
| `p_pref_camera_pro_aperture_key` | `aperture` | 直接使用（去掉 `f/` 前缀） |
| `p_pref_qc_camera_pro_exposure_value_key` | `exposureComp` | 加 `+`/`-` 前缀 |
| `p_pref_camera_whitebalance_key_new` | `whiteBalance` | 直接使用 |
| `p_pref_focus_position_key` | `focusMode` | 值映射（见下表） |
| `p_pref_camera_manually_lens_` | `focusMode` | 镜头类型字符串 |

### 对焦位置映射

| focus_position 值 | focusMode 含义 |
|-------------------|----------------|
| `0` | 微距（最近对焦） |
| `1000` | 无穷远 |
| `500` | 中等距离 |
| 其他 | 手动对焦位置 |

---

## 7. 解析伪代码

```dart
class XiaomiPreset {
  final String type;        // "Manual" or "Style"
  final String author;      // "lin", "official_2"
  final String displayName;
  final int timestamp;
  
  // Style 参数（-100 ~ +100）
  int? tone;
  int? colorTemp;
  int? colorTone;
  int? vibrance;
  int? texture;
  
  // Manual 参数
  int? iso;
  int? exposureTimeNs;  // 纳秒
  double? aperture;
  double? exposureValue;
  int? whiteBalance;
  int? focusPosition;
  String? lensType;
  double? zoomRetain;
  bool? autoExposure;
}

/// 从 ZIP 文件名解析元数据
XiaomiPreset parseZipFileName(String fileName) {
  // Style_lin_1704957679226_夜景人像.zip
  final name = fileName.replaceAll('.zip', '');
  final parts = name.split('_');
  
  return XiaomiPreset(
    type: parts[0],                    // "Style"
    author: parts[1],                  // "lin"
    timestamp: int.parse(parts[2]),    // 1704957679226
    displayName: parts.sublist(3).join('_'), // "夜景人像"
  );
}

/// 从 ZIP 内文件名解析参数
void parseZipEntry(String fileName, XiaomiPreset preset) {
  if (!fileName.startsWith('p_pref_')) return;
  
  // p_pref_qc_camera_iso_key_500
  final parts = fileName.split('_');
  final key = parts.sublist(2, parts.length - 1).join('_');
  final value = parts.last;
  
  switch (key) {
    case 'qc_camera_iso_key':
      preset.iso = int.tryParse(value);
      break;
    case 'qc_camera_exposuretime_key':
      preset.exposureTimeNs = int.tryParse(value);
      break;
    // ... 其他键
  }
}
```

---

## 8. 安全默认值

当参数缺失时使用以下默认值：

| 参数 | 默认值 |
|------|--------|
| ISO | 自动（不设置） |
| 快门 | 自动（不设置） |
| 光圈 | 自动（不设置） |
| 白平衡 | 自动（不设置） |
| 曝光补偿 | 0 |
| 色调/色温/纹理/饱和度 | 0 |
| 对焦位置 | 自动 |

---

## 9. 注意事项

1. **文件名编码**：displayName 支持中文，需确保 ZIP 编码正确
2. **空文件内容**：所有参数文件内容为空，值在文件名中
3. **前缀不可删**：`Manual_` / `Style_` 是系统识别的标识
4. **浮点数精度**：保留 2 位小数
5. **时间戳格式**：毫秒级 Unix 时间戳

---

## 10. 参考 ZIP 文件位置

- 风格预设：`/Users/acmilan/Desktop/camera/1.风格预设包39种/`
- 参数预设：`/Users/acmilan/Desktop/camera/2.参数预设33种/`
