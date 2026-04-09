import 'dart:async';

import 'package:flutter/material.dart';

/// A countdown timer that ticks down from [duration].
/// When it expires it calls [onExpired] and shows a "time's up" state.
class RantTimer extends StatefulWidget {
  const RantTimer({
    super.key,
    this.duration = const Duration(minutes: 5),
    this.onExpired,
  });

  final Duration duration;
  final VoidCallback? onExpired;

  @override
  State<RantTimer> createState() => _RantTimerState();
}

class _RantTimerState extends State<RantTimer> {
  late Duration _remaining;
  Timer? _timer;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.duration;
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer _) {
    if (_remaining.inSeconds <= 0) {
      setState(() => _expired = true);
      _timer?.cancel();
      widget.onExpired?.call();
      return;
    }
    setState(() => _remaining -= const Duration(seconds: 1));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _label {
    if (_expired) return "Time's up!";
    final m = _remaining.inMinutes.toString().padLeft(2, '0');
    final s = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _expired
        ? theme.colorScheme.error
        : _remaining.inSeconds < 60
            ? theme.colorScheme.error
            : theme.colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.timer_outlined, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          _label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
