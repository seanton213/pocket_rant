import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_rant/models/rant.dart';
import 'package:pocket_rant/providers/rants_provider.dart';

Rant _rant(String id, Mood before, [Mood? after]) => Rant(
      id: id,
      content: 'words words words',
      moodBefore: before,
      moodAfter: after,
      createdAt: DateTime(2024),
    );

void main() {
  group('RantStats', () {
    test('empty list produces zero stats', () {
      final stats = RantStats.from([]);
      expect(stats.total, 0);
      expect(stats.totalWords, 0);
      expect(stats.feltBetterCount, 0);
      expect(stats.feltBetterPercent, 0);
      expect(stats.mostCommonMood, isNull);
    });

    test('counts total and words', () {
      final stats = RantStats.from([
        _rant('1', Mood.fuming),
        _rant('2', Mood.annoyed),
      ]);
      expect(stats.total, 2);
      expect(stats.totalWords, 6); // 3 words each
    });

    test('counts feltBetter correctly', () {
      final stats = RantStats.from([
        _rant('1', Mood.fuming, Mood.meh),    // felt better
        _rant('2', Mood.fuming, Mood.fuming),  // no change
        _rant('3', Mood.meh),                  // no after mood
      ]);
      expect(stats.feltBetterCount, 1);
      expect(stats.feltBetterPercent.round(), 33);
    });

    test('mostCommonMood returns the mode', () {
      final stats = RantStats.from([
        _rant('1', Mood.frustrated),
        _rant('2', Mood.frustrated),
        _rant('3', Mood.annoyed),
      ]);
      expect(stats.mostCommonMood, Mood.frustrated);
    });
  });
}
