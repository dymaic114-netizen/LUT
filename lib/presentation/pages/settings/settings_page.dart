import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          // 缓存管理
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: const Text('清理缓存'),
            subtitle: const Text('清理预览图和临时文件'),
            onTap: () => _clearCache(context),
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('存储位置'),
            subtitle: FutureBuilder<String>(
              future: _getStoragePath(),
              builder: (_, snap) => Text(
                snap.data ?? '加载中...',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          const Divider(),
          // 关于
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('关于'),
            subtitle: const Text('LUT Library v1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('开源许可'),
            subtitle: const Text('MIT License'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'LUT Library',
              applicationVersion: '1.0.0',
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'LUT Library — 开源 LUT 管理工具\n管理、预览、导出你的 .cube LUT 文件',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Future<String> _getStoragePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  Future<void> _clearCache(BuildContext context) async {
    final tempDir = await getTemporaryDirectory();
    final previewsDir = Directory('${(await getApplicationDocumentsDirectory()).path}/lut_previews');

    int deleted = 0;
    for (final dir in [tempDir, previewsDir]) {
      if (!await dir.exists()) continue;
      await for (final entity in dir.list()) {
        if (entity is File) {
          try {
            await entity.delete();
            deleted++;
          } catch (_) {}
        }
      }
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已清理 $deleted 个文件')),
      );
    }
  }
}
