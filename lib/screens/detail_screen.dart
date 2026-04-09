import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/rant.dart';
import '../providers/rants_provider.dart';
import '../widgets/mood_selector.dart';

class DetailScreen extends ConsumerWidget {
  const DetailScreen({super.key, required this.id, this.promptMoodAfter = false});

  final String id;

  /// When true (coming straight from compose), prompt the user to log how
  /// they feel now that they've vented.
  final bool promptMoodAfter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rant = ref.watch(rantByIdProvider(id));
    if (rant == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Rant not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMd().format(rant.createdAt)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _MoodRow(rant: rant),
            const SizedBox(height: 20),
            _RantBody(rant: rant),
            const SizedBox(height: 32),
            if (rant.moodAfter == null)
              _PostRantMoodPicker(rant: rant, ref: ref)
            else
              _PostRantSummary(rant: rant),
            const SizedBox(height: 40),
            OutlinedButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.arrow_back_outlined),
              label: const Text('Back to rants'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodRow extends StatelessWidget {
  const _MoodRow({required this.rant});
  final Rant rant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _MoodBadge(mood: rant.moodBefore, label: 'Before'),
        if (rant.moodAfter != null) ...[
          const SizedBox(width: 8),
          Icon(Icons.arrow_forward, color: theme.colorScheme.outline),
          const SizedBox(width: 8),
          _MoodBadge(mood: rant.moodAfter!, label: 'After'),
        ],
        const Spacer(),
        Text(
          '${rant.wordCount} words',
          style: theme.textTheme.labelSmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
      ],
    );
  }
}

class _MoodBadge extends StatelessWidget {
  const _MoodBadge({required this.mood, required this.label});
  final Mood mood;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(mood.emoji, style: const TextStyle(fontSize: 32)),
        Text(
          label,
          style: theme.textTheme.labelSmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
      ],
    );
  }
}

class _RantBody extends StatelessWidget {
  const _RantBody({required this.rant});
  final Rant rant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(rant.content, style: theme.textTheme.bodyLarge),
    );
  }
}

class _PostRantMoodPicker extends ConsumerStatefulWidget {
  const _PostRantMoodPicker({required this.rant, required this.ref});
  final Rant rant;
  final WidgetRef ref;

  @override
  ConsumerState<_PostRantMoodPicker> createState() =>
      _PostRantMoodPickerState();
}

class _PostRantMoodPickerState extends ConsumerState<_PostRantMoodPicker> {
  Mood? _selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MoodSelector(
          selected: _selected,
          onChanged: (m) => setState(() => _selected = m),
          label: 'How do you feel now?',
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _selected == null
              ? null
              : () => ref
                  .read(rantsProvider.notifier)
                  .setMoodAfter(widget.rant.id, _selected!),
          child: const Text('Log it'),
        ),
      ],
    );
  }
}

class _PostRantSummary extends StatelessWidget {
  const _PostRantSummary({required this.rant});
  final Rant rant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final message = rant.feltBetter
        ? 'Ranting helped. Good to know. 📈'
        : 'Still not great. Sometimes that\'s just Tuesday. 🫠';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: rant.feltBetter
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message, style: theme.textTheme.bodyMedium),
    );
  }
}
