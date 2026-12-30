import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AntoraController> buildController({
    DateTime? now,
    Map<String, Object> initialPrefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    final storage = await StorageService.create();
    final controller = AntoraController(
      storage: storage,
      clock: () => now ?? DateTime(2026, 12, 30, 10, 0),
    );
    await controller.load();
    return controller;
  }

  test('loads seed data and returns deterministic Pair of the Day', () async {
    final c1 = await buildController(now: DateTime(2026, 12, 30, 8, 0));
    final c2 = await buildController(now: DateTime(2026, 12, 30, 22, 0));
    final nextDay = await buildController(now: DateTime(2026, 12, 31, 8, 0));

    expect(c1.isLoaded, isTrue);
    expect(c1.topics.length, 8);
    expect(c1.allPairs.length, 100);
    expect(c1.pairOfTheDay, equals(c2.pairOfTheDay));
    expect(c1.pairOfTheDay, isNot(equals(nextDay.pairOfTheDay)));
  });

  test('handles bookmarks, notes, mastery, and topic completion %', () async {
    final controller = await buildController();
    final dailyPairs = controller.pairsForTopic('daily');
    final first = dailyPairs.first;

    await controller.toggleBookmark(first.id);
    expect(controller.bookmarkedPairs.map((p) => p.id), contains(first.id));

    await controller.savePersonalNote(first.id, 'Use in polite emails.');
    expect(controller.notedPairs.map((p) => p.id), contains(first.id));
    expect(controller.progressFor(first.id).personalNote, 'Use in polite emails.');

    await controller.setMasteryLevel(first.id, MasteryLevel.mastered);
    expect(controller.masteredCount, 1);
    expect(
      controller.topicCompletion('daily'),
      closeTo(1 / dailyPairs.length, 0.0001),
    );
  });

  test('records practice sessions, updates streak, weak pairs, and history', () async {
    final controller = await buildController(now: DateTime(2026, 12, 30, 9, 0));

    final session = await controller.recordPracticeSession(
      mode: PracticeMode.contextQuiz,
      topicId: 'daily',
      practicedPairIds: const ['daily_01', 'daily_02', 'daily_03'],
      missedPairIds: const ['daily_02'],
    );

    expect(session.score, 2);
    expect(session.total, 3);
    expect(controller.practiceHistory.length, 1);
    expect(controller.todayPracticeCount, 3);
    expect(controller.streakDays, 1);
    expect(controller.weakPairs.map((p) => p.id), contains('daily_02'));

    // Repeating correct attempt promotes daily_01 to mastered (2/2 = 100%).
    await controller.recordPairAttempt('daily_01', isCorrect: true);
    expect(controller.progressFor('daily_01').masteryLevel, MasteryLevel.mastered);
    expect(controller.todayPracticeCount, 4);
  });

  test('supports custom pair CRUD and persistence across reloads', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    final created = await controller.addCustomPair(
      const AntonymPair(
        id: '',
        word: 'crisp',
        antonym: 'soggy',
        partOfSpeech: PartOfSpeech.adjective,
        topicId: 'describing',
        difficulty: DifficultyLevel.intermediate,
        simpleExplanation: 'Dry and crunchy vs. overly wet and soft.',
        wordExample: 'Toast the bread until crisp.',
        antonymExample: 'The fries turned soggy in the box.',
      ),
    );

    expect(created.isCustom, isTrue);
    expect(controller.customPairs.length, 1);
    expect(controller.allPairs.length, 101);

    await controller.updateCustomPair(
      created.copyWith(nuanceNotes: 'Great for food descriptions.'),
    );
    expect(
      controller.pairById(created.id)?.nuanceNotes,
      'Great for food descriptions.',
    );

    final reloaded = AntoraController(storage: storage);
    await reloaded.load();
    expect(reloaded.customPairs.length, 1);
    expect(reloaded.pairById(created.id)?.word, 'crisp');

    await reloaded.deleteCustomPair(created.id);
    expect(reloaded.customPairs, isEmpty);
  });

  test('updates settings and resets progress safely', () async {
    final controller = await buildController();

    await controller.updateSettings(
      controller.settings.copyWith(
        themeMode: ThemeMode.dark,
        dailyGoal: 20,
        largeText: true,
      ),
    );
    expect(controller.settings.themeMode, ThemeMode.dark);
    expect(controller.settings.dailyGoal, 20);
    expect(controller.settings.largeText, isTrue);

    await controller.toggleBookmark('daily_01');
    await controller.resetProgress();
    expect(controller.bookmarkedPairs, isEmpty);
    expect(controller.settings.dailyGoal, 20);
  });
}
