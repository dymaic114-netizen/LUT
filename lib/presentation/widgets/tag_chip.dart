import 'package:flutter/material.dart';

class TagChipBar extends StatelessWidget {
  const TagChipBar({
    super.key,
    required this.availableTags,
    required this.selectedTags,
    required this.onChanged,
  });

  final List<String> availableTags;
  final List<String> selectedTags;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    if (availableTags.isEmpty) return const SizedBox.shrink();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Wrap(
        spacing: 6,
        runAlignment: WrapAlignment.center,
        children: availableTags.map((tag) {
          final isSelected = selectedTags.contains(tag);
          return FilterChip(
            label: Text(tag),
            selected: isSelected,
            onSelected: (selected) {
              final next = List<String>.from(selectedTags);
              if (selected) {
                next.add(tag);
              } else {
                next.remove(tag);
              }
              onChanged(next);
            },
          );
        }).toList(),
      ),
    );
  }
}
