import 'package:camera_param_carrier/domain/models/preset_card.dart';

class ParamStats {
  const ParamStats({
    required this.totalCards,
    required this.ratedCards,
    required this.topIso,
    required this.topAperture,
    required this.topFocal,
    required this.ratingDistribution,
  });

  final int totalCards;
  final int ratedCards;
  final Map<int, int> topIso; // ISO value -> count
  final Map<String, int> topAperture; // Aperture string -> count
  final Map<String, int> topFocal; // Focal length string -> count
  final Map<int, int> ratingDistribution; // 1-5 -> count

  double get averageRating {
    if (ratingDistribution.isEmpty) return 0;
    int total = 0;
    int count = 0;
    ratingDistribution.forEach((rating, cnt) {
      total += rating * cnt;
      count += cnt;
    });
    return count > 0 ? total / count : 0;
  }
}

class ParamStatsService {
  static ParamStats compute(List<PresetCard> cards) {
    final isoCounts = <int, int>{};
    final apertureCounts = <String, int>{};
    final focalCounts = <String, int>{};
    final ratingCounts = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    var ratedCards = 0;

    for (final card in cards) {
      final p = card.parameters;
      if (p != null) {
        if (p.iso != null) {
          isoCounts[p.iso!] = (isoCounts[p.iso!] ?? 0) + 1;
        }
        if (p.aperture != null) {
          apertureCounts[p.aperture!] = (apertureCounts[p.aperture!] ?? 0) + 1;
        }
        if (p.focalLength != null) {
          focalCounts[p.focalLength!] = (focalCounts[p.focalLength!] ?? 0) + 1;
        }
      }
      if (card.userRating != null) {
        ratingCounts[card.userRating!] = (ratingCounts[card.userRating!] ?? 0) + 1;
        ratedCards++;
      }
    }

    return ParamStats(
      totalCards: cards.length,
      ratedCards: ratedCards,
      topIso: _topEntries(isoCounts, 5),
      topAperture: _topEntries(apertureCounts, 5),
      topFocal: _topEntries(focalCounts, 5),
      ratingDistribution: ratingCounts,
    );
  }

  static Map<K, int> _topEntries<K>(Map<K, int> counts, int limit) {
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(sorted.take(limit));
  }
}
