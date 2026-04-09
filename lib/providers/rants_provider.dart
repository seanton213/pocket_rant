import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/rant.dart';

const _storageKey = 'pocket_rant_rants';
const _uuid = Uuid();

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});

class RantsNotifier extends AsyncNotifier<List<Rant>> {
  late SharedPreferences _prefs;

  @override
  Future<List<Rant>> build() async {
    _prefs = ref.watch(sharedPreferencesProvider);
    return _load();
  }

  List<Rant> _load() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) return [];
    return Rant.listFromJson(raw);
  }

  Future<void> _persist(List<Rant> rants) async {
    await _prefs.setString(_storageKey, Rant.listToJson(rants));
  }

  Future<Rant> add({
    required String content,
    required Mood moodBefore,
    Mood? moodAfter,
  }) async {
    final rant = Rant(
      id: _uuid.v4(),
      content: content,
      moodBefore: moodBefore,
      moodAfter: moodAfter,
      createdAt: DateTime.now(),
    );
    final updated = [rant, ...state.requireValue];
    await _persist(updated);
    state = AsyncData(updated);
    return rant;
  }

  Future<void> setMoodAfter(String id, Mood mood) async {
    final updated = state.requireValue.map((r) {
      return r.id == id ? r.copyWith(moodAfter: mood) : r;
    }).toList();
    await _persist(updated);
    state = AsyncData(updated);
  }

  Future<void> delete(String id) async {
    final updated = state.requireValue.where((r) => r.id != id).toList();
    await _persist(updated);
    state = AsyncData(updated);
  }
}

final rantsProvider =
    AsyncNotifierProvider<RantsNotifier, List<Rant>>(RantsNotifier.new);

// Derived providers — computed from rantsProvider, no extra state to sync.

final rantByIdProvider = Provider.family<Rant?, String>((ref, id) {
  return ref
      .watch(rantsProvider)
      .whenData((rants) => rants.firstWhere((r) => r.id == id, orElse: () => throw StateError('Rant $id not found')))
      .valueOrNull;
});

final rantStatsProvider = Provider<RantStats>((ref) {
  final rants = ref.watch(rantsProvider).valueOrNull ?? [];
  return RantStats.from(rants);
});

class RantStats {
  const RantStats({
    required this.total,
    required this.totalWords,
    required this.feltBetterCount,
    required this.moodCounts,
  });

  final int total;
  final int totalWords;
  final int feltBetterCount;
  final Map<Mood, int> moodCounts;

  double get feltBetterPercent =>
      total == 0 ? 0 : feltBetterCount / total * 100;

  Mood? get mostCommonMood {
    if (moodCounts.isEmpty) return null;
    return moodCounts.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  factory RantStats.from(List<Rant> rants) {
    final moodCounts = <Mood, int>{};
    var feltBetter = 0;
    var words = 0;

    for (final r in rants) {
      moodCounts[r.moodBefore] = (moodCounts[r.moodBefore] ?? 0) + 1;
      words += r.wordCount;
      if (r.feltBetter) feltBetter++;
    }

    return RantStats(
      total: rants.length,
      totalWords: words,
      feltBetterCount: feltBetter,
      moodCounts: moodCounts,
    );
  }
}
