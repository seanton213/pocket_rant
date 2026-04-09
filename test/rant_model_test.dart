import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_rant/models/rant.dart';

void main() {
  group('Rant', () {
    final base = Rant(
      id: 'test-id',
      content: 'I cannot believe the printer is out of ink again',
      moodBefore: Mood.frustrated,
      createdAt: DateTime(2024, 6, 1, 9, 0),
    );

    test('wordCount counts correctly', () {
      expect(base.wordCount, 9);
    });

    test('wordCount is 0 for empty content', () {
      final empty = base.copyWith(content: '   ');
      expect(empty.wordCount, 0);
    });

    test('feltBetter is false when moodAfter is null', () {
      expect(base.feltBetter, isFalse);
    });

    test('feltBetter is true when moodAfter index > moodBefore index', () {
      // Mood.meh (index 5) > Mood.frustrated (index 1) — calmer = higher index
      final rant = base.copyWith(moodAfter: Mood.meh);
      expect(rant.feltBetter, isTrue);
    });

    test('feltBetter is false when moodAfter index <= moodBefore index', () {
      final rant = base.copyWith(moodAfter: Mood.fuming);
      expect(rant.feltBetter, isFalse);
    });

    test('round-trips through JSON', () {
      final json = base.toJson();
      final restored = Rant.fromJson(json);

      expect(restored.id, base.id);
      expect(restored.content, base.content);
      expect(restored.moodBefore, base.moodBefore);
      expect(restored.moodAfter, base.moodAfter);
      expect(restored.createdAt, base.createdAt);
    });

    test('list round-trips through JSON', () {
      final rants = [base, base.copyWith(moodAfter: Mood.meh)];
      final restored = Rant.listFromJson(Rant.listToJson(rants));

      expect(restored.length, 2);
      expect(restored.first.id, base.id);
    });
  });

  group('Mood', () {
    test('all moods have non-empty emoji and label', () {
      for (final mood in Mood.values) {
        expect(mood.emoji, isNotEmpty);
        expect(mood.label, isNotEmpty);
      }
    });
  });
}
