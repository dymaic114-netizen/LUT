import 'dart:io';

import 'package:camera_param_carrier/data/services/param_text_parser.dart';
import 'package:camera_param_carrier/presentation/widgets/param_import_sheet.dart';

import 'package:camera_param_carrier/application/providers/database_provider.dart';
import 'package:camera_param_carrier/application/providers/exif_provider.dart';
import 'package:camera_param_carrier/application/providers/preset_provider.dart';
import 'package:camera_param_carrier/domain/models/camera_params.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:camera_param_carrier/domain/models/preset_notes.dart';
import 'package:camera_param_carrier/domain/models/preset_type.dart';
import 'package:camera_param_carrier/domain/models/style_params.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class PresetForm extends ConsumerStatefulWidget {
  const PresetForm({
    super.key,
    this.initialCard,
    required this.onSave,
  });

  final PresetCard? initialCard;
  final void Function(PresetCard card) onSave;

  @override
  ConsumerState<PresetForm> createState() => _PresetFormState();
}

class _PresetFormState extends ConsumerState<PresetForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _isoController = TextEditingController();
  final _shutterController = TextEditingController();
  final _apertureController = TextEditingController();
  final _focalLengthController = TextEditingController();
  final _whiteBalanceController = TextEditingController();
  final _exposureCompController = TextEditingController();
  final _locationController = TextEditingController();
  final _weatherController = TextEditingController();
  final _lightingController = TextEditingController();
  final _accessoriesController = TextEditingController();
  final _userNotesController = TextEditingController();
  final _tagInputController = TextEditingController();
  final _toneController = TextEditingController();
  final _colorTempController = TextEditingController();
  final _colorToneController = TextEditingController();
  final _vibranceController = TextEditingController();
  final _textureController = TextEditingController();

  PresetType _type = PresetType.manual;
  String? _sampleImagePath;
  String? _lutFilePath;
  List<String> _tags = [];
  Set<String> _exifFilledFields = {};
  bool _isSaving = false;
  bool _isParsingExif = false;

  late final String _uuid;
  late final bool _isEditMode;

  static const _shutterPresets = ['1/60"', '1/125"', '1/250"', '1/500"', '1/1000"'];
  static const _aperturePresets = ['f/1.8', 'f/2.8', 'f/4', 'f/5.6', 'f/8', 'f/11'];

  static const _sceneTemplates = <_SceneTemplate>[
    _SceneTemplate(name: '夜景', iso: '1600', shutter: '2"', aperture: 'f/1.8'),
    _SceneTemplate(name: '日光', iso: '100', shutter: '1/500"', aperture: 'f/8'),
    _SceneTemplate(name: '人像', iso: '200', shutter: '1/200"', aperture: 'f/2.8'),
  ];

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.initialCard != null;
    _uuid = _isEditMode ? widget.initialCard!.uuid : const Uuid().v4();

    if (_isEditMode) {
      final card = widget.initialCard!;
      _nameController.text = card.name;
      _type = card.type;
      _tags = List.from(card.tags);
      _sampleImagePath = card.sampleImagePath;
      _lutFilePath = card.lutFilePath;

      if (card.parameters != null) {
        final p = card.parameters!;
        _isoController.text = p.iso?.toString() ?? '';
        _shutterController.text = p.shutterSpeed ?? '';
        _apertureController.text = p.aperture ?? '';
        _focalLengthController.text = p.focalLength ?? '';
        _whiteBalanceController.text = p.whiteBalance?.toString() ?? '';
        _exposureCompController.text = p.exposureComp ?? '';
      }

      if (card.notes != null) {
        final n = card.notes!;
        _locationController.text = n.location ?? '';
        _weatherController.text = n.weather ?? '';
        _lightingController.text = n.lighting ?? '';
        _accessoriesController.text = n.accessories ?? '';
        _userNotesController.text = n.userNotes ?? '';
      }

      if (card.styleParams != null) {
        final sp = card.styleParams!;
        _toneController.text = sp.tone?.toString() ?? '';
        _colorTempController.text = sp.colorTemp?.toString() ?? '';
        _colorToneController.text = sp.colorTone?.toString() ?? '';
        _vibranceController.text = sp.vibrance?.toString() ?? '';
        _textureController.text = sp.texture?.toString() ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _isoController.dispose();
    _shutterController.dispose();
    _apertureController.dispose();
    _focalLengthController.dispose();
    _whiteBalanceController.dispose();
    _exposureCompController.dispose();
    _locationController.dispose();
    _weatherController.dispose();
    _lightingController.dispose();
    _accessoriesController.dispose();
    _userNotesController.dispose();
    _tagInputController.dispose();
    _toneController.dispose();
    _colorTempController.dispose();
    _colorToneController.dispose();
    _vibranceController.dispose();
    _textureController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.gallery);
    if (xFile == null) return;

    final appDir = await getApplicationDocumentsDirectory();
    final sampleDir = Directory('${appDir.path}/samples/');
    if (!sampleDir.existsSync()) await sampleDir.create(recursive: true);

    final ext = xFile.path.split('.').last;
    final destPath = '${sampleDir.path}${const Uuid().v4()}.$ext';
    await File(xFile.path).copy(destPath);

    setState(() {
      _sampleImagePath = destPath;
      _isParsingExif = true;
    });

    await ref.read(exifParseProvider.notifier).parseExif(destPath);

    if (!mounted) return;
    final exifState = ref.read(exifParseProvider);
    exifState.whenData((params) {
      if (params != null) _fillExifParams(params);
    });

    setState(() => _isParsingExif = false);
  }

  void _fillExifParams(CameraParams params) {
    final filled = <String>{};

    if (params.iso != null) {
      _isoController.text = params.iso.toString();
      filled.add('iso');
    }
    if (params.shutterSpeed != null) {
      _shutterController.text = params.shutterSpeed!;
      filled.add('shutterSpeed');
    }
    if (params.aperture != null) {
      _apertureController.text = params.aperture!;
      filled.add('aperture');
    }
    if (params.focalLength != null) {
      _focalLengthController.text = params.focalLength!;
      filled.add('focalLength');
    }
    if (params.whiteBalance != null) {
      _whiteBalanceController.text = params.whiteBalance.toString();
      filled.add('whiteBalance');
    }
    if (params.exposureComp != null) {
      _exposureCompController.text = params.exposureComp!;
      filled.add('exposureComp');
    }

    setState(() => _exifFilledFields = filled);
  }

  void _applySceneTemplate(_SceneTemplate template) {
    setState(() {
      _isoController.text = template.iso;
      _shutterController.text = template.shutter;
      _apertureController.text = template.aperture;
      _exifFilledFields.clear();
    });
  }

  void _addTag() {
    final text = _tagInputController.text.trim();
    if (text.isEmpty) return;
    if (_tags.length >= 10) return;
    if (_tags.contains(text)) {
      _tagInputController.clear();
      return;
    }
    setState(() {
      _tags.add(text);
      _tagInputController.clear();
    });
  }

  void _removeTag(String tag) {
    setState(() => _tags.remove(tag));
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_nameController.text.trim().isEmpty) return;

    setState(() => _isSaving = true);

    try {
      final now = DateTime.now();
      final params = CameraParams(
        iso: int.tryParse(_isoController.text),
        shutterSpeed: _shutterController.text.isEmpty ? null : _shutterController.text,
        aperture: _apertureController.text.isEmpty ? null : _apertureController.text,
        focalLength: _focalLengthController.text.isEmpty ? null : _focalLengthController.text,
        whiteBalance: int.tryParse(_whiteBalanceController.text),
        exposureComp: _exposureCompController.text.isEmpty ? null : _exposureCompController.text,
      );

      final notes = PresetNotes(
        location: _locationController.text.isEmpty ? null : _locationController.text,
        weather: _weatherController.text.isEmpty ? null : _weatherController.text,
        lighting: _lightingController.text.isEmpty ? null : _lightingController.text,
        accessories: _accessoriesController.text.isEmpty ? null : _accessoriesController.text,
        userNotes: _userNotesController.text.isEmpty ? null : _userNotesController.text,
      );

      final hasStyleInput = _toneController.text.isNotEmpty ||
          _colorTempController.text.isNotEmpty ||
          _colorToneController.text.isNotEmpty ||
          _vibranceController.text.isNotEmpty ||
          _textureController.text.isNotEmpty;

      final styleParams = hasStyleInput
          ? StyleParams(
              tone: int.tryParse(_toneController.text),
              colorTemp: int.tryParse(_colorTempController.text),
              colorTone: int.tryParse(_colorToneController.text),
              vibrance: int.tryParse(_vibranceController.text),
              texture: int.tryParse(_textureController.text),
            )
          : null;

      final card = PresetCard(
        id: _isEditMode ? widget.initialCard!.id : 0,
        uuid: _uuid,
        name: _nameController.text.trim(),
        type: _type,
        tags: _tags,
        createdAt: _isEditMode ? widget.initialCard!.createdAt : now,
        updatedAt: now,
        sampleImagePath: _sampleImagePath,
        parameters: params,
        styleParams: styleParams,
        notes: notes,
        lutFilePath: _lutFilePath,
      );

      final repo = ref.read(presetRepositoryProvider);
      if (_isEditMode) {
        await repo.update(card);
        widget.onSave(card);
      } else {
        final inserted = await repo.insert(card);
        ref.invalidate(presetListProvider);
        widget.onSave(inserted);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Photo + LUT row — primary actions
          _buildImagePicker(),
          const SizedBox(height: 10),
          if (_type == PresetType.style)
            _buildLutFilePicker(),
          if (_type == PresetType.style)
            const SizedBox(height: 10),
          _buildNameField(),
          const SizedBox(height: 10),
          _buildTypeSelector(),
          const SizedBox(height: 16),

          // Params section — optional, visually de-emphasized
          _buildParamsSection(),
          const SizedBox(height: 12),
          _buildStyleParamsSection(),
          const SizedBox(height: 12),
          _buildNotesSection(),
          const SizedBox(height: 12),
          _buildTagSection(),
          const SizedBox(height: 24),
          _buildSaveButton(),
        ],
      ),
    );
  }

  Widget _buildImagePicker() {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: _isParsingExif ? null : _pickImage,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: _isParsingExif
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 8),
                    Text('正在解析 EXIF...',
                        style: TextStyle(color: colorScheme.onSurfaceVariant)),
                  ],
                ),
              )
            : _sampleImagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          File(_sampleImagePath!),
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colorScheme.surface.withValues(alpha: 0.8),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.refresh,
                              color: colorScheme.onSurface,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 48,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '点击从相册选择',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: '预设名称',
        border: OutlineInputBorder(),
      ),
      validator: (v) => (v == null || v.trim().isEmpty) ? '请输入预设名称' : null,
    );
  }

  Widget _buildTypeSelector() {
    return SegmentedButton<PresetType>(
      segments: const [
        ButtonSegment(value: PresetType.manual, label: Text('Manual')),
        ButtonSegment(value: PresetType.style, label: Text('Style')),
      ],
      selected: {_type},
      onSelectionChanged: (s) => setState(() => _type = s.first),
    );
  }

  Widget _buildSceneTemplates() {
    return Wrap(
      spacing: 8,
      children: _sceneTemplates.map((t) {
        return ActionChip(
          label: Text(t.name),
          onPressed: () => _applySceneTemplate(t),
        );
      }).toList(),
    );
  }

  Widget _buildSmartImportButton() {
    return InkWell(
      onTap: () => ParamImportSheet.show(context, _applyParsedParams),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome,
                size: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text('智能识别',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                )),
          ],
        ),
      ),
    );
  }

  void _applyParsedParams(ParsedParams params) {
    setState(() {
      // Preset name
      if (params.presetName != null && _nameController.text.isEmpty) {
        _nameController.text = params.presetName!;
      }
      // Camera params
      if (params.iso != null) {
        _isoController.text = params.iso.toString();
        _exifFilledFields.add('iso');
      }
      if (params.shutterSpeed != null) {
        _shutterController.text = params.shutterSpeed!;
        _exifFilledFields.add('shutterSpeed');
      }
      if (params.aperture != null) {
        _apertureController.text = params.aperture!;
        _exifFilledFields.add('aperture');
      }
      if (params.focalLength != null) {
        _focalLengthController.text = params.focalLength!;
        _exifFilledFields.add('focalLength');
      }
      if (params.whiteBalance != null) {
        _whiteBalanceController.text = params.whiteBalance.toString();
        _exifFilledFields.add('whiteBalance');
      }
      if (params.exposureComp != null) {
        _exposureCompController.text = params.exposureComp!;
        _exifFilledFields.add('exposureComp');
      }
      // Style params
      if (params.tone != null) {
        _toneController.text = params.tone.toString();
      }
      if (params.colorTemp != null) {
        _colorTempController.text = params.colorTemp.toString();
      }
      if (params.colorTone != null) {
        _colorToneController.text = params.colorTone.toString();
      }
      if (params.vibrance != null) {
        _vibranceController.text = params.vibrance.toString();
      }
      if (params.texture != null) {
        _textureController.text = params.texture.toString();
      }
      // Notes
      if (params.location != null) {
        _locationController.text = params.location!;
      }
      if (params.weather != null) {
        _weatherController.text = params.weather!;
      }
      if (params.lighting != null) {
        _lightingController.text = params.lighting!;
      }
      if (params.accessories != null) {
        _accessoriesController.text = params.accessories!;
      }
      if (params.userNotes != null) {
        _userNotesController.text = params.userNotes!;
      }
    });
  }

  Widget _buildParamsSection() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(top: 8, bottom: 4),
      initiallyExpanded: _isEditMode,
      title: Row(
        children: [
          Text('参数（可选）',
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              )),
          const SizedBox(width: 8),
          _buildSmartImportButton(),
        ],
      ),
      children: [
        _buildSceneTemplates(),
        const SizedBox(height: 8),
        _buildParamField(
          controller: _isoController,
          label: 'ISO',
          exifKey: 'iso',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 8),
        _buildParamFieldWithPresets(
          controller: _shutterController,
          label: '快门速度',
          exifKey: 'shutterSpeed',
          presets: _shutterPresets,
        ),
        const SizedBox(height: 8),
        _buildParamFieldWithPresets(
          controller: _apertureController,
          label: '光圈',
          exifKey: 'aperture',
          presets: _aperturePresets,
        ),
        const SizedBox(height: 8),
        _buildParamField(
          controller: _focalLengthController,
          label: '焦距',
          exifKey: 'focalLength',
        ),
        const SizedBox(height: 8),
        _buildParamField(
          controller: _whiteBalanceController,
          label: '白平衡 (K)',
          exifKey: 'whiteBalance',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 8),
        _buildParamField(
          controller: _exposureCompController,
          label: '曝光补偿',
          exifKey: 'exposureComp',
        ),
      ],
    );
  }

  Widget _buildParamField({
    required TextEditingController controller,
    required String label,
    required String exifKey,
    TextInputType? keyboardType,
  }) {
    final isExifFilled = _exifFilledFields.contains(exifKey);
    final borderColor = isExifFilled ? Colors.green : null;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
        enabledBorder: borderColor != null
            ? OutlineInputBorder(borderSide: BorderSide(color: borderColor))
            : null,
      ),
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildParamFieldWithPresets({
    required TextEditingController controller,
    required String label,
    required String exifKey,
    required List<String> presets,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildParamField(controller: controller, label: label, exifKey: exifKey),
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          children: presets.map((v) {
            return InkWell(
              onTap: () {
                controller.text = v;
                setState(() {});
              },
              borderRadius: BorderRadius.circular(4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(v, style: Theme.of(context).textTheme.labelSmall),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return ExpansionTile(
      title: Text('备注', style: Theme.of(context).textTheme.titleSmall),
      initiallyExpanded: _isEditMode,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: '地点',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _weatherController,
                decoration: const InputDecoration(
                  labelText: '天气',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _lightingController,
                decoration: const InputDecoration(
                  labelText: '光线',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _accessoriesController,
                decoration: const InputDecoration(
                  labelText: '附件',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _userNotesController,
                decoration: const InputDecoration(
                  labelText: '自由备注',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTagSection() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('标签 (${_tags.length}/10)',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        if (_tags.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: _tags.map((tag) {
              return Chip(
                label: Text(tag),
                onDeleted: () => _removeTag(tag),
                deleteIconColor: colorScheme.onSurfaceVariant,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
        if (_tags.length < 10)
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _tagInputController,
                  decoration: const InputDecoration(
                    hintText: '输入标签',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onFieldSubmitted: (_) => _addTag(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                icon: const Icon(Icons.add),
                onPressed: _addTag,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildStyleParamsSection() {
    return ExpansionTile(
      title: Text('风格参数', style: Theme.of(context).textTheme.titleSmall),
      initiallyExpanded: _isEditMode && widget.initialCard?.styleParams != null,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildStyleField(_toneController, '色调 (-100~100)')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildStyleField(_colorTempController, '色温偏移')),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildStyleField(_colorToneController, '色调风格')),
                  const SizedBox(width: 8),
                  Expanded(child: _buildStyleField(_vibranceController, '自然饱和度')),
                ],
              ),
              const SizedBox(height: 8),
              _buildStyleField(_textureController, '纹理'),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildStyleField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _buildLutFilePicker() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LUT 文件', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        InkWell(
          onTap: _pickLutFile,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.gradient_outlined, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _lutFilePath != null
                        ? _lutFilePath!.split('/').last
                        : '点击选择 .cube 文件',
                    style: TextStyle(
                      color: _lutFilePath != null
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (_lutFilePath != null)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(() => _lutFilePath = null),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickLutFile() async {
    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['cube', 'CUBE'],
        allowMultiple: false,
      );
    } catch (_) {
      result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );
    }

    if (result == null || result.files.isEmpty) return;

    final filePath = result.files.first.path;
    if (filePath == null) return;

    final ext = filePath.split('.').last.toLowerCase();
    if (ext != 'cube') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择 .cube 格式的 LUT 文件')),
      );
      return;
    }

    // Copy to app private directory for persistent access
    final file = File(filePath);
    final dir = await getApplicationDocumentsDirectory();
    final lutDir = Directory('${dir.path}/luts/');
    if (!lutDir.existsSync()) await lutDir.create(recursive: true);

    final fileName = filePath.split('/').last;
    final destPath = '${lutDir.path}$fileName';
    await file.copy(destPath);

    setState(() => _lutFilePath = destPath);
  }

  Widget _buildSaveButton() {
    return FilledButton(
      onPressed: _isSaving ? null : _handleSave,
      child: _isSaving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(_isEditMode ? '保存修改' : '创建预设'),
    );
  }
}

class _SceneTemplate {
  const _SceneTemplate({
    required this.name,
    required this.iso,
    required this.shutter,
    required this.aperture,
  });

  final String name;
  final String iso;
  final String shutter;
  final String aperture;
}
