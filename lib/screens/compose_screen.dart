import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/rant.dart';
import '../providers/rants_provider.dart';
import '../widgets/mood_selector.dart';
import '../widgets/rant_timer.dart';

class ComposeScreen extends ConsumerStatefulWidget {
  const ComposeScreen({super.key});

  @override
  ConsumerState<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends ConsumerState<ComposeScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  Mood? _moodBefore;
  bool _timerEnabled = false;
  bool _saving = false;

  static const _maxWords = 1000;

  int get _wordCount => _controller.text.trim().isEmpty
      ? 0
      : _controller.text.trim().split(RegExp(r'\s+')).length;

  bool get _canSave => _moodBefore != null && _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_canSave || _saving) return;
    setState(() => _saving = true);

    final rant = await ref.read(rantsProvider.notifier).add(
          content: _controller.text.trim(),
          moodBefore: _moodBefore!,
        );

    if (!mounted) return;
    // Push to detail to let user log their post-rant mood
    context.pushReplacement('/rant/${rant.id}', extra: true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Rant'),
        actions: [
          if (_timerEnabled)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: RantTimer(onExpired: () {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Time's up — wrap it up!")),
                    );
                  }
                }),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoodSelector(
              selected: _moodBefore,
              onChanged: (m) => setState(() => _moodBefore = m),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              maxLines: null,
              minLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Say it. Nobody\'s watching.',
                alignLabelWithHint: true,
                counterText: '$_wordCount / $_maxWords words',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.timer_outlined,
                    size: 16, color: theme.colorScheme.outline),
                const SizedBox(width: 8),
                Text('5-min timer', style: theme.textTheme.bodySmall),
                const SizedBox(width: 4),
                Switch(
                  value: _timerEnabled,
                  onChanged: (v) => setState(() => _timerEnabled = v),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _canSave ? _save : null,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save & rate how you feel'),
            ),
          ],
        ),
      ),
    );
  }
}
