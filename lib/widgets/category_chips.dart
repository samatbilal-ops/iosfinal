import 'package:flutter/material.dart';

/// Horizontal list of category filter chips (All / Sport / Classic / Casual).
class CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  static const Map<String, IconData> _icons = {
    'All': Icons.apps,
    'Sport': Icons.directions_run,
    'Classic': Icons.workspace_premium_outlined,
    'Casual': Icons.weekend_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = categories[i];
          return ChoiceChip(
            avatar: Icon(_icons[c] ?? Icons.label_outline, size: 18),
            label: Text(c),
            selected: c == selected,
            onSelected: (_) => onSelected(c),
          );
        },
      ),
    );
  }
}
