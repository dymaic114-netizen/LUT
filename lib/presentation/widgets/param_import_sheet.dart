import 'package:camera_param_carrier/data/services/ocr_param_parser.dart';
import 'package:camera_param_carrier/data/services/param_text_parser.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class ParamImportSheet extends StatefulWidget {
  const ParamImportSheet({super.key, required this.onResult});

  final ValueChanged<ParsedParams> onResult;

  static Future<void> show(BuildContext context, ValueChanged<ParsedParams> onResult) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ParamImportSheet(onResult: onResult),
    );
  }

  @override
  State<ParamImportSheet> createState() => _ParamImportSheetState();
}

class _ParamImportSheetState extends State<ParamImportSheet> {
  final _controller = TextEditingController();
  ParsedParams? _parsed;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
              ),
              child: Row(
                children: [
                  Text('智能识别', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  TextButton(
                    onPressed: _parsed != null && _parsed!.hasAny
                        ? () {
                            Navigator.pop(context);
                            widget.onResult(_parsed!);
                          }
                        : null,
                    child: const Text('确认'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Text input
                    TextField(
                      controller: _controller,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: '粘贴参数文本，如：ISO 400 快门 1/320 光圈 f/1.8',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.content_paste),
                          onPressed: _pasteFromClipboard,
                          tooltip: '粘贴',
                        ),
                      ),
                      onChanged: (_) => setState(() => _parsed = null),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _parseText,
                            icon: const Icon(Icons.text_fields),
                            label: const Text('解析文本'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _loading ? null : _pickImage,
                            icon: _loading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.image_outlined),
                            label: const Text('图片识别'),
                          ),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, size: 16, color: colorScheme.error),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(_error!, style: TextStyle(color: colorScheme.onErrorContainer)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (_parsed != null && _parsed!.hasAny) ...[
                      const SizedBox(height: 16),
                      Text('识别结果', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      _ParsedResult(params: _parsed!),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null) {
      _controller.text = data.text!;
      setState(() => _parsed = null);
    }
  }

  void _parseText() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final result = ParamTextParser.parse(text);
    setState(() {
      _parsed = result;
      _error = result.hasAny ? null : '未能识别参数，请检查文本格式';
    });
  }

  Future<void> _pickImage() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final picker = ImagePicker();
      final xFile = await picker.pickImage(source: ImageSource.gallery);
      if (xFile == null) {
        setState(() => _loading = false);
        return;
      }

      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final inputImage = InputImage.fromFilePath(xFile.path);
      final recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      _controller.text = recognizedText.text;

      final result = OcrParamParser.parse(recognizedText);
      setState(() {
        _parsed = result;
        _loading = false;
        _error = result.hasAny ? null : '未能识别参数，请检查图片内容';
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = '图片识别失败: $e';
      });
    }
  }
}

class _ParsedResult extends StatelessWidget {
  const _ParsedResult({required this.params});

  final ParsedParams params;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final entries = <_ParamEntry>[
      if (params.presetName != null) _ParamEntry('预设名', params.presetName!),
      if (params.iso != null) _ParamEntry('ISO', '${params.iso}'),
      if (params.shutterSpeed != null) _ParamEntry('快门', params.shutterSpeed!),
      if (params.aperture != null) _ParamEntry('光圈', params.aperture!),
      if (params.focalLength != null) _ParamEntry('焦距', params.focalLength!),
      if (params.whiteBalance != null) _ParamEntry('白平衡', '${params.whiteBalance}K'),
      if (params.exposureComp != null) _ParamEntry('曝光补偿', params.exposureComp!),
      if (params.deviceModel != null) _ParamEntry('设备', params.deviceModel!),
      if (params.tone != null) _ParamEntry('色调', '${params.tone}'),
      if (params.colorTemp != null) _ParamEntry('色温偏移', '${params.colorTemp}'),
      if (params.colorTone != null) _ParamEntry('色调风格', '${params.colorTone}'),
      if (params.vibrance != null) _ParamEntry('自然饱和度', '${params.vibrance}'),
      if (params.texture != null) _ParamEntry('纹理', '${params.texture}'),
      if (params.location != null) _ParamEntry('地点', params.location!),
      if (params.weather != null) _ParamEntry('天气', params.weather!),
      if (params.lighting != null) _ParamEntry('光线', params.lighting!),
      if (params.accessories != null) _ParamEntry('附件', params.accessories!),
      if (params.userNotes != null) _ParamEntry('备注', params.userNotes!),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        children: entries.map((e) => RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '${e.label}: ',
                style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              TextSpan(
                text: e.value,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }
}

class _ParamEntry {
  const _ParamEntry(this.label, this.value);
  final String label;
  final String value;
}
