import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/rant.dart';

class RantCard extends StatelessWidget {
  const RantCard({
    super.key,
    required this.rant,
    required this.onTap,
    required this.onDelete,
  });

  final Rant rant;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    rant.moodBefore.emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                  if (rant.moodAfter != null) ...[
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_forward,
                        size: 14, color: colorScheme.outline),
                    const SizedBox(width: 4),
                    Text(
                      rant.moodAfter!.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                    if (rant.feltBetter) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.trending_up,
                          size: 14, color: colorScheme.primary),
                    ],
                  ],
                  const Spacer(),
                  Text(
                    _formatDate(rant.createdAt),
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: colorScheme.outline),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    color: colorScheme.outline,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                rant.content,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '${rant.wordCount} words',
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: colorScheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year &&
        dt.month == now.month &&
        dt.day == now.day) {
      return DateFormat.jm().format(dt);
    }
    return DateFormat.MMMd().format(dt);
  }
}
