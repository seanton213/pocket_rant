import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_rant/models/rant.dart';
import 'package:pocket_rant/providers/rants_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds a [ProviderContainer] wired to a fresh in-memory SharedPreferences.
Future<ProviderContainer> makeContainer({String? existingJson}) async {
  SharedPreferences.setMockInitialValues(
    existingJson != null ? {'pocket_rant_rants': existingJson} : {},
  );
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
}

void main() {
  group('RantsNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      container = await makeContainer();
    });

    tearDown(() => container.dispose());

    test('starts empty', () async {
      final rants = await container.read(rantsProvider.future);
      expect(rants, isEmpty);
    });

    test('add inserts a rant at the front', () async {
      await container.read(rantsProvider.notifier).add(
            content: 'My wifi dropped mid-call',
            moodBefore: Mood.frustrated,
          );
      await container.read(rantsProvider.notifier).add(
            content: 'And then it happened again',
            moodBefore: Mood.fuming,
          );

      final rants = await container.read(rantsProvider.future);
      expect(rants.length, 2);
      // Most recent first
      expect(rants.first.content, 'And then it happened again');
    });

    test('add persists content and mood correctly', () async {
      await container.read(rantsProvider.notifier).add(
            content: 'I cannot believe the printer is out of ink again',
            moodBefore: Mood.annoyed,
            moodAfter: Mood.meh,
          );

      final rant = (await container.read(rantsProvider.future)).first;
      expect(rant.content, 'I cannot believe the printer is out of ink again');
      expect(rant.moodBefore, Mood.annoyed);
      expect(rant.moodAfter, Mood.meh);
      expect(rant.id, isNotEmpty);
      expect(rant.createdAt, isA<DateTime>());
    });

    test('delete removes the correct rant', () async {
      await container.read(rantsProvider.notifier).add(
            content: 'Rant one',
            moodBefore: Mood.meh,
          );
      final target = await container.read(rantsProvider.notifier).add(
            content: 'Rant two',
            moodBefore: Mood.fuming,
          );

      await container.read(rantsProvider.notifier).delete(target.id);

      final rants = await container.read(rantsProvider.future);
      expect(rants.length, 1);
      expect(rants.first.content, 'Rant one');
    });

    test('delete on unknown id is a no-op', () async {
      await container.read(rantsProvider.notifier).add(
            content: 'Rant one',
            moodBefore: Mood.meh,
          );

      await container.read(rantsProvider.notifier).delete('does-not-exist');

      final rants = await container.read(rantsProvider.future);
      expect(rants.length, 1);
    });

    test('setMoodAfter updates only the target rant', () async {
      final first = await container.read(rantsProvider.notifier).add(
            content: 'First',
            moodBefore: Mood.frustrated,
          );
      await container.read(rantsProvider.notifier).add(
            content: 'Second',
            moodBefore: Mood.fuming,
          );

      await container.read(rantsProvider.notifier).setMoodAfter(
            first.id,
            Mood.meh,
          );

      final rants = await container.read(rantsProvider.future);
      final updated = rants.firstWhere((r) => r.id == first.id);
      final untouched = rants.firstWhere((r) => r.id != first.id);

      expect(updated.moodAfter, Mood.meh);
      expect(untouched.moodAfter, isNull);
    });

    test('state survives a fresh container reading the same prefs', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final c1 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      await c1.read(rantsProvider.notifier).add(
            content: 'Persisted rant',
            moodBefore: Mood.overwhelmed,
          );
      c1.dispose();

      // Second container reads the same prefs instance (simulates app restart)
      final c2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      final rants = await c2.read(rantsProvider.future);
      c2.dispose();

      expect(rants.length, 1);
      expect(rants.first.content, 'Persisted rant');
    });
  });
}
