import 'package:camera_param_carrier/application/providers/param_search_provider.dart';
import 'package:camera_param_carrier/domain/models/preset_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ParamSearchPage extends ConsumerWidget {
  const ParamSearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(paramSearchQueryNotifierProvider);
    final resultsAsync = ref.watch(paramSearchResultsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('参数搜索'),
        actions: [
          if (query.hasAnyFilter)
            TextButton(
              onPressed: () {
                ref.read(paramSearchQueryNotifierProvider.notifier).reset();
              },
              child: const Text('重置'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ISO range
                _RangeFilter(
                  label: 'ISO',
                  min: query.isoMin?.toDouble() ?? 50,
                  max: query.isoMax?.toDouble() ?? 25600,
                  rangeMin: 50,
                  rangeMax: 25600,
                  hasFilter: query.isoMin != null || query.isoMax != null,
                  formatLabel: (v) => v.round().toString(),
                  onChanged: (values) {
                    final newQuery = query.copyWith(
                      isoMin: values.start.round(),
                      isoMax: values.end.round(),
                    );
                    ref
                        .read(paramSearchQueryNotifierProvider.notifier)
                        .updateQuery(newQuery);
                  },
                  onClear: () {
                    final newQuery = query.copyWith(clearIso: true);
                    ref
                        .read(paramSearchQueryNotifierProvider.notifier)
                        .updateQuery(newQuery);
                  },
                ),

                const SizedBox(height: 12),

                // Aperture range
                _RangeFilter(
                  label: '光圈',
                  min: query.apertureMin ?? 1.0,
                  max: query.apertureMax ?? 22.0,
                  rangeMin: 1.0,
                  rangeMax: 22.0,
                  hasFilter:
                      query.apertureMin != null || query.apertureMax != null,
                  formatLabel: (v) => 'f/${v.toStringAsFixed(1)}',
                  onChanged: (values) {
                    final newQuery = query.copyWith(
                      apertureMin: values.start,
                      apertureMax: values.end,
                    );
                    ref
                        .read(paramSearchQueryNotifierProvider.notifier)
                        .updateQuery(newQuery);
                  },
                  onClear: () {
                    final newQuery = query.copyWith(clearAperture: true);
                    ref
                        .read(paramSearchQueryNotifierProvider.notifier)
                        .updateQuery(newQuery);
                  },
                ),

                const SizedBox(height: 12),

                // Focal length range
                _RangeFilter(
                  label: '焦距',
                  min: query.focalMin ?? 7,
                  max: query.focalMax ?? 600,
                  rangeMin: 7,
                  rangeMax: 600,
                  hasFilter: query.focalMin != null || query.focalMax != null,
                  formatLabel: (v) => '${v.round()}mm',
                  onChanged: (values) {
                    final newQuery = query.copyWith(
                      focalMin: values.start,
                      focalMax: values.end,
                    );
                    ref
                        .read(paramSearchQueryNotifierProvider.notifier)
                        .updateQuery(newQuery);
                  },
                  onClear: () {
                    final newQuery = query.copyWith(clearFocal: true);
                    ref
                        .read(paramSearchQueryNotifierProvider.notifier)
                        .updateQuery(newQuery);
                  },
                ),

                const SizedBox(height: 12),

                // Rating filter
                Row(
                  children: [
                    SizedBox(
                      width: 60,
                      child: Text('评分',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant)),
                    ),
                    const SizedBox(width: 12),
                    for (int i = 1; i <= 5; i++)
                      GestureDetector(
                        onTap: () {
                          final newRating =
                              query.minRating == i ? null : i;
                          final newQuery = newRating == null
                              ? query.copyWith(clearRating: true)
                              : query.copyWith(minRating: newRating);
                          ref
                              .read(paramSearchQueryNotifierProvider.notifier)
                              .updateQuery(newQuery);
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            query.minRating != null && i <= query.minRating!
                                ? Icons.star
                                : Icons.star_border,
                            size: 28,
                            color: query.minRating != null &&
                                    i <= query.minRating!
                                ? Colors.amber
                                : colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      query.minRating != null
                          ? '${query.minRating}星及以上'
                          : '不限',
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 24),

          // Search button / results
          if (query.hasAnyFilter)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => ref.invalidate(paramSearchResultsProvider),
                  child: const Text('搜索'),
                ),
              ),
            ),

          const SizedBox(height: 8),

          // Results
          Expanded(
            child: resultsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('搜索失败: $error')),
              data: (results) {
                if (!query.hasAnyFilter) {
                  return Center(
                    child: Text(
                      '设置参数范围后点击搜索',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant),
                    ),
                  );
                }
                if (results.isEmpty) {
                  return Center(
                    child: Text(
                      '未找到匹配的预设',
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant),
                    ),
                  );
                }
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '找到 ${results.length} 个结果',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _SearchResults(presets: results),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeFilter extends StatelessWidget {
  const _RangeFilter({
    required this.label,
    required this.min,
    required this.max,
    required this.rangeMin,
    required this.rangeMax,
    required this.hasFilter,
    required this.formatLabel,
    required this.onChanged,
    required this.onClear,
  });

  final String label;
  final double min;
  final double max;
  final double rangeMin;
  final double rangeMax;
  final bool hasFilter;
  final String Function(double) formatLabel;
  final ValueChanged<RangeValues> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(label,
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant)),
        ),
        Expanded(
          child: RangeSlider(
            values: RangeValues(min, max),
            min: rangeMin,
            max: rangeMax,
            onChanged: onChanged,
            activeColor: colorScheme.primary,
            inactiveColor: colorScheme.primaryContainer,
          ),
        ),
        SizedBox(
          width: 100,
          child: Text(
            '${formatLabel(min)} ~ ${formatLabel(max)}',
            style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant),
          ),
        ),
        if (hasFilter)
          IconButton(
            icon: Icon(Icons.close, size: 16, color: colorScheme.error),
            onPressed: onClear,
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.presets});

  final List<PresetCard> presets;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: presets.length,
      itemBuilder: (context, index) {
        final preset = presets[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: preset.thumbnailPath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      preset.thumbnailPath!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(Icons.photo),
                    ),
                  )
                : const Icon(Icons.photo_camera_outlined),
            title: Text(preset.name),
            subtitle: _buildParamSummary(preset),
            trailing: preset.userRating != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text('${preset.userRating}',
                          style: Theme.of(context).textTheme.labelSmall),
                    ],
                  )
                : null,
            onTap: () => context.push('/preset/${preset.uuid}'),
          ),
        );
      },
    );
  }

  Widget _buildParamSummary(PresetCard preset) {
    final p = preset.parameters;
    if (p == null) return const SizedBox.shrink();

    final parts = <String>[];
    if (p.iso != null) parts.add('ISO ${p.iso}');
    if (p.shutterSpeed != null) parts.add(p.shutterSpeed!);
    if (p.aperture != null) parts.add(p.aperture!);
    if (parts.isEmpty) return const SizedBox.shrink();

    return Text(parts.join(' · '),
        style: const TextStyle(fontSize: 12));
  }
}
