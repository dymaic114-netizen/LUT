import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D0D),
        title: const Text('设置'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const SizedBox(height: 8),
          _SectionHeader('存储'),
          _SettingsTile(
            icon: Icons.cleaning_services_outlined,
            title: '清理缓存',
            subtitle: '清理预览图和临时文件',
            onTap: () => _clearCache(context),
          ),
          _SettingsTile(
            icon: Icons.folder_outlined,
            title: '存储位置',
            trailing: FutureBuilder<String>(
              future: _getStoragePath(),
              builder: (_, snap) => Text(
                snap.data ?? '…',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: const Color(0xFF8E8E93),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SectionHeader('关于'),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: '版本',
            trailing: Text('1.0.0',
                style: GoogleFonts.dmSans(
                  fontSize: 12,
                  color: const Color(0xFF8E8E93),
                )),
          ),
          _SettingsTile(
            icon: Icons.code_rounded,
            title: '开源许可',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'LUT Library',
              applicationVersion: '1.0.0',
            ),
          ),
          const SizedBox(height: 40),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'LUT Library\n开源 LUT 管理工具',
              style: GoogleFonts.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF8E8E93).withValues(alpha: 0.5),
                height: 1.6,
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
    final previewsDir = Directory(
        '${(await getApplicationDocumentsDirectory()).path}/lut_previews');

    int deleted = 0;
    for (final dir in [tempDir, previewsDir]) {
      if (!await dir.exists()) continue;
      await for (final entity in dir.list()) {
        if (entity is File) {
          try { await entity.delete(); deleted++; } catch (_) {}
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Text(title,
          style: GoogleFonts.dmSans(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
            color: const Color(0xFFFF6B00),
          )),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFFAEAEB2)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFFFAFAF5),
                      )),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: const Color(0xFF8E8E93),
                        )),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
