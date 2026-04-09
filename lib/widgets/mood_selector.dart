import 'package:flutter/material.dart';

import '../models/rant.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.label = 'How are you feeling?',
  });

  final Mood? selected;
  final ValueChanged<Mood> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: Mood.values.map((mood) {
            final isSelected = mood == selected;
            return ChoiceChip(
              label: Text('${mood.emoji} ${mood.label}'),
              selected: isSelected,
              onSelected: (_) => onChanged(mood),
              selectedColor: theme.colorScheme.primaryContainer,
            );
          }).toList(),
        ),
      ],
    );
  }
}
