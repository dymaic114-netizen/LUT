import 'package:camera_param_carrier/application/providers/param_stats_provider.dart';
import 'package:camera_param_carrier/data/services/param_stats_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ParamStatsPage extends ConsumerWidget {
  const ParamStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(paramStatsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('拍摄统计')),
      body: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: colorScheme.error),
              const SizedBox(height: 12),
              Text('加载失败'),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(paramStatsProvider),
                child: const Text('重试'),
              ),
            ],
          ),
        ),
        data: (stats) => _StatsContent(stats: stats),
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.stats});

  final ParamStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (stats.totalCards == 0) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bar_chart_outlined,
              size: 64,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              '还没有预设数据',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(
                    label: '预设总数',
                    value: '${stats.totalCards}',
                    icon: Icons.photo_library_outlined,
                  ),
                  _StatItem(
                    label: '已评分',
                    value: '${stats.ratedCards}',
                    icon: Icons.star_outline,
                  ),
                  if (stats.ratedCards > 0)
                    _StatItem(
                      label: '平均评分',
                      value: stats.averageRating.toStringAsFixed(1),
                      icon: Icons.trending_up_outlined,
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Top ISO
          if (stats.topIso.isNotEmpty) ...[
            _SectionTitle(title: '最常用 ISO'),
            const SizedBox(height: 8),
            _BarChart(
              data: stats.topIso.map((k, v) => MapEntry('ISO $k', v)),
              maxCount: stats.topIso.values.first,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 16),
          ],

          // Top Aperture
          if (stats.topAperture.isNotEmpty) ...[
            _SectionTitle(title: '最常用光圈'),
            const SizedBox(height: 8),
            _BarChart(
              data: stats.topAperture,
              maxCount: stats.topAperture.values.first,
              color: colorScheme.tertiary,
            ),
            const SizedBox(height: 16),
          ],

          // Top Focal Length
          if (stats.topFocal.isNotEmpty) ...[
            _SectionTitle(title: '最常用焦距'),
            const SizedBox(height: 8),
            _BarChart(
              data: stats.topFocal,
              maxCount: stats.topFocal.values.first,
              color: colorScheme.secondary,
            ),
            const SizedBox(height: 16),
          ],

          // Rating distribution
          if (stats.ratedCards > 0) ...[
            _SectionTitle(title: '评分分布'),
            const SizedBox(height: 8),
            _RatingDistribution(distribution: stats.ratingDistribution),
          ],
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: theme.textTheme.titleLarge),
        Text(label,
            style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.bar_chart, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Text(title, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.data,
    required this.maxCount,
    required this.color,
  });

  final Map<String, int> data;
  final int maxCount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: data.entries.map((entry) {
            final fraction = maxCount > 0 ? entry.value / maxCount : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      entry.key,
                      style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: fraction,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(color),
                        minHeight: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 32,
                    child: Text(
                      '${entry.value}',
                      style: theme.textTheme.labelSmall,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _RatingDistribution extends StatelessWidget {
  const _RatingDistribution({required this.distribution});

  final Map<int, int> distribution;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxCount = distribution.values.fold(0, (a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [5, 4, 3, 2, 1].map((rating) {
            final count = distribution[rating] ?? 0;
            final fraction = maxCount > 0 ? count / maxCount : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Row(
                      children: List.generate(
                        5,
                        (i) => Icon(
                          i < rating ? Icons.star : Icons.star_border,
                          size: 14,
                          color: i < rating ? Colors.amber : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: fraction,
                        backgroundColor: Colors.amber.withValues(alpha: 0.1),
                        valueColor: const AlwaysStoppedAnimation(Colors.amber),
                        minHeight: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 24,
                    child: Text(
                      '$count',
                      style: theme.textTheme.labelSmall,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
