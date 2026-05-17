import 'package:camera_param_carrier/core/failures/app_failure.dart';

class XiaomiSchemaVersion {
  const XiaomiSchemaVersion({
    required this.version,
    required this.hyperosVersion,
    required this.devices,
  });

  final int version;
  final String hyperosVersion;
  final List<String> devices;

  bool matchesDevice(String deviceModel) => devices.contains(deviceModel);

  Map<String, dynamic> toMap() => {
        'version': version,
        'hyperosVersion': hyperosVersion,
        'devices': devices,
      };

  static XiaomiSchemaVersion fromMap(Map<String, dynamic> map) =>
      XiaomiSchemaVersion(
        version: map['version'] as int? ?? 3,
        hyperosVersion: map['hyperosVersion'] as String? ?? 'unknown',
        devices: (map['devices'] as List?)?.cast<String>() ?? [],
      );
}

class XiaomiSchemaRegistry {
  const XiaomiSchemaRegistry({required this.versions});

  final List<XiaomiSchemaVersion> versions;

  XiaomiSchemaVersion matchDevice(String deviceModel) {
    for (final v in versions) {
      if (v.matchesDevice(deviceModel)) return v;
    }
    if (versions.isNotEmpty) return versions.last;
    throw XiaomiCompatFailure(deviceModel, 'no_schema_available');
  }

  Map<String, dynamic> toMap() => {
        'versions': versions.map((v) => v.toMap()).toList(),
      };

  static XiaomiSchemaRegistry fromMap(Map<String, dynamic> json) {
    final list = json['versions'] as List? ?? [];
    return XiaomiSchemaRegistry(
      versions: list
          .map((item) =>
              XiaomiSchemaVersion.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
