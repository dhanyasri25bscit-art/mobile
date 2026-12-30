import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/services/storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<StorageService> createService([
    Map<String, Object> initialValues = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(initialValues);
    return StorageService.create();
  }

  test('returns safe defaults when storage is empty', () async {
    final storage = await createService();

    expect(storage.loadPairProgress(), isEmpty);
    expect(storage.loadCustomPairs(), isEmpty);
    expect(storage.loadPracticeHistory(), isEmpty);
    expect(storage.loadStreakData(), equals(StreakData.empty));
    expect(storage.loadSettings(), equals(AppSettings.defaults));
  });

  test('persists and restores all Antora data cleanly', () async {
    final storage = await createService();

    final progress = {
      'daily_01': UserPairProgress(
        pairId: 'daily_01',
        masteryLevel: MasteryLevel.mastered,
        timesPracticed: 6,
        timesCorrect: 5,
        lastPracticedAt: DateTime.utc(2026, 12, 30, 6, 30),
        isBookmarked: true,
        personalNote: 'Use "politely disagree" in meetings.',
      ),
    };
    const customPairs = [
      AntonymPair(
        id: 'custom_01',
        word: 'sharp',
        antonym: 'blunt',
        partOfSpeech: PartOfSpeech.adjective,
        topicId: 'describing',
        difficulty: DifficultyLevel.beginner,
        simpleExplanation: 'Having a fine edge vs. rounded edge.',
        wordExample: 'Be careful with that sharp knife.',
        antonymExample: 'The old pencil turned blunt.',
        isCustom: true,
      ),
    ];
    final history = [
      PracticeSession(
        id: 'sess_01',
        topicId: 'daily',
        mode: PracticeMode.contextQuiz,
        score: 9,
        total: 10,
        missedPairIds: const ['daily_04'],
        completedAt: DateTime.utc(2026, 12, 30, 7, 0),
      ),
    ];
    final streak = StreakData(
      currentStreak: 4,
      longestStreak: 7,
      lastActiveDate: '2026-12-30',
      practicedTodayCount: 10,
      recentActiveDates: const ['2026-12-27', '2026-12-28', '2026-12-29', '2026-12-30'],
    );
    const settings = AppSettings(
      themeMode: ThemeMode.dark,
      dailyGoal: 15,
      largeText: true,
      highContrast: true,
      onboardingDone: true,
    );

    await storage.savePairProgress(progress);
    await storage.saveCustomPairs(customPairs);
    await storage.savePracticeHistory(history);
    await storage.saveStreakData(streak);
    await storage.saveSettings(settings);

    expect(storage.loadPairProgress(), equals(progress));
    expect(storage.loadCustomPairs(), equals(customPairs));
    expect(storage.loadPracticeHistory(), equals(history));
    expect(storage.loadStreakData(), equals(streak));
    expect(storage.loadSettings(), equals(settings));
  });

  test('falls back gracefully on corrupted JSON and wrong types', () async {
    final storage = await createService({
      StorageService.pairProgressKey: '{not valid json',
      StorageService.customPairsKey: '["oops", 42]',
      StorageService.practiceHistoryKey: '{"wrong":"shape"}',
      StorageService.streakDataKey: 12345,
      StorageService.appSettingsKey: '[1,2,3]',
    });

    expect(storage.loadPairProgress(), isEmpty);
    expect(storage.loadCustomPairs(), isEmpty);
    expect(storage.loadPracticeHistory(), isEmpty);
    expect(storage.loadStreakData(), equals(StreakData.empty));
    expect(storage.loadSettings(), equals(AppSettings.defaults));
  });

  test('skips corrupted items while keeping valid entries in lists and maps', () async {
    final validPair = const AntonymPair(
      id: 'custom_ok',
      word: 'fast',
      antonym: 'slow',
      partOfSpeech: PartOfSpeech.adjective,
      topicId: 'actions',
      difficulty: DifficultyLevel.beginner,
      simpleExplanation: 'Quickly moving vs. moving with little speed.',
      wordExample: 'The fast train saves an hour.',
      antonymExample: 'A slow walk helps me unwind.',
      isCustom: true,
    ).toJson();

    final storage = await createService({
      StorageService.customPairsKey: jsonEncode([
        validPair,
        {'id': '', 'word': 'missing', 'antonym': 'id'},
        'corrupt',
      ]),
      StorageService.pairProgressKey: jsonEncode({
        'daily_02': {
          'pairId': 'daily_02',
          'masteryLevel': 'learning',
          'timesPracticed': 2,
          'timesCorrect': 1,
          'isBookmarked': true,
          'personalNote': 'Keep reviewing',
        },
        'bad': 'not-a-map',
      }),
    });

    final loadedPairs = storage.loadCustomPairs();
    expect(loadedPairs.length, 1);
    expect(loadedPairs.first.id, 'custom_ok');

    final loadedProgress = storage.loadPairProgress();
    expect(loadedProgress.keys, ['daily_02']);
    expect(loadedProgress['daily_02']?.isBookmarked, isTrue);
  });

  test('StreakData.recordActivity handles same day, consecutive day, and gaps', () {
    final day1 = DateTime(2026, 12, 28, 9);
    final day2 = DateTime(2026, 12, 29, 10);
    final day5 = DateTime(2027, 1, 1, 8);

    final s1 = StreakData.empty.recordActivity(date: day1, completedCount: 5);
    expect(s1.currentStreak, 1);
    expect(s1.longestStreak, 1);
    expect(s1.practicedTodayCount, 5);

    final s1Again = s1.recordActivity(date: day1, completedCount: 3);
    expect(s1Again.currentStreak, 1);
    expect(s1Again.practicedTodayCount, 8);

    final s2 = s1Again.recordActivity(date: day2, completedCount: 10);
    expect(s2.currentStreak, 2);
    expect(s2.longestStreak, 2);
    expect(s2.practicedTodayCount, 10);

    final s5 = s2.recordActivity(date: day5, completedCount: 4);
    expect(s5.currentStreak, 1);
    expect(s5.longestStreak, 2);
    expect(s5.practicedTodayCount, 4);
    expect(s5.recentActiveDates, ['2026-12-28', '2026-12-29', '2027-01-01']);
  });

  test('resetProgress and clearAll remove expected keys', () async {
    final storage = await createService();
    await storage.savePairProgress({
      'daily_01': const UserPairProgress(pairId: 'daily_01', isBookmarked: true),
    });
    await storage.saveCustomPairs(const [
      AntonymPair(
        id: 'c1',
        word: 'open',
        antonym: 'closed',
        partOfSpeech: PartOfSpeech.adjective,
        topicId: 'daily',
        difficulty: DifficultyLevel.beginner,
        simpleExplanation: 'Allowing entry vs. shut.',
        wordExample: 'The shop is open.',
        antonymExample: 'The gate is closed.',
        isCustom: true,
      ),
    ]);
    await storage.savePracticeHistory([
      PracticeSession(
        id: 's1',
        mode: PracticeMode.flashcards,
        score: 5,
        total: 5,
        completedAt: DateTime.utc(2026, 12, 30),
      ),
    ]);
    await storage.saveStreakData(StreakData(currentStreak: 3));
    await storage.saveSettings(const AppSettings(dailyGoal: 20));

    await storage.resetProgress();
    expect(storage.loadPairProgress(), isEmpty);
    expect(storage.loadPracticeHistory(), isEmpty);
    expect(storage.loadStreakData(), equals(StreakData.empty));
    expect(storage.loadCustomPairs(), hasLength(1));
    expect(storage.loadSettings().dailyGoal, 20);

    await storage.clearAll();
    expect(storage.loadCustomPairs(), isEmpty);
    expect(storage.loadSettings(), equals(AppSettings.defaults));
  });
}
