import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/rant.dart';
import '../providers/rants_provider.dart';
import '../widgets/rant_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rantsAsync = ref.watch(rantsProvider);
    final stats = ref.watch(rantStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PocketRant'),
        centerTitle: false,
        actions: [
          if (stats.total > 0)
            IconButton(
              icon: const Icon(Icons.bar_chart_outlined),
              tooltip: 'Stats',
              onPressed: () => _showStats(context, stats),
            ),
        ],
      ),
      body: rantsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Something went wrong: $e')),
        data: (rants) => rants.isEmpty
            ? _EmptyState(onStart: () => context.push('/compose'))
            : _RantList(rants: rants, ref: ref),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/compose'),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Let it out'),
      ),
    );
  }

  void _showStats(BuildContext context, RantStats stats) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _StatsSheet(stats: stats),
    );
  }
}

class _RantList extends ConsumerWidget {
  const _RantList({required this.rants, required this.ref});

  final List<Rant> rants;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: rants.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final rant = rants[i];
        return RantCard(
          rant: rant,
          onTap: () => context.push('/rant/${rant.id}'),
          onDelete: () => _confirmDelete(context, ref, rant.id),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this rant?'),
        content: const Text('It will be gone forever. No take-backs.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(rantsProvider.notifier).delete(id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('😤', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'Nothing to rant about?',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Sure. We believe you.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Start ranting'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsSheet extends StatelessWidget {
  const _StatsSheet({required this.stats});

  final RantStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mood = stats.mostCommonMood;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your rant report', style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          _StatRow(
            emoji: '📝',
            label: 'Total rants',
            value: '${stats.total}',
          ),
          _StatRow(
            emoji: '✍️',
            label: 'Words spilled',
            value: '${stats.totalWords}',
          ),
          _StatRow(
            emoji: '📈',
            label: 'Felt better after',
            value: '${stats.feltBetterPercent.toStringAsFixed(0)}%',
          ),
          if (mood != null)
            _StatRow(
              emoji: mood.emoji,
              label: 'Most common mood',
              value: mood.label,
            ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.emoji,
    required this.label,
    required this.value,
  });

  final String emoji;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: theme.textTheme.bodyLarge),
          ),
          Text(value,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
