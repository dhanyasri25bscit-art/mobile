import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:antora/models/models.dart';

void main() {
  group('AntonymPair', () {
    test('supports JSON round-trip and copyWith', () {
      const pair = AntonymPair(
        id: 'pair_01',
        word: 'expand',
        antonym: 'shrink',
        partOfSpeech: PartOfSpeech.verb,
        topicId: 'daily',
        difficulty: DifficultyLevel.beginner,
        simpleExplanation: 'To grow larger vs. to become smaller.',
        wordExample: 'We plan to expand our study notes this week.',
        antonymExample: 'The wool sweater might shrink in hot water.',
        nuanceNotes: 'Gradable change in size, amount, or scope.',
        isGradable: true,
        commonPrefix: null,
        isCustom: false,
      );

      final decoded = AntonymPair.fromJson(pair.toJson());
      expect(decoded, equals(pair));

      final updated = pair.copyWith(commonPrefix: 'un-', isCustom: true);
      expect(updated.commonPrefix, 'un-');
      expect(updated.isCustom, isTrue);

      final cleared = updated.copyWith(clearCommonPrefix: true);
      expect(cleared.commonPrefix, isNull);
    });

    test('falls back safely on unknown enum names', () {
      final decoded = AntonymPair.fromJson({
        'id': 'p2',
        'word': 'clear',
        'antonym': 'unclear',
        'partOfSpeech': 'unknown_pos',
        'difficulty': 'expert_x',
      });
      expect(decoded.partOfSpeech, PartOfSpeech.adjective);
      expect(decoded.difficulty, DifficultyLevel.beginner);
    });
  });

  group('AntonymTopic', () {
    test('supports JSON round-trip and copyWith', () {
      const topic = AntonymTopic(
        id: 'emotions',
        name: 'Emotions & Tone',
        icon: 'mood',
        description: 'Express feelings and nuance clearly.',
        colorToken: 'antonymAccent',
      );

      final decoded = AntonymTopic.fromJson(topic.toJson());
      expect(decoded, equals(topic));
      expect(topic.copyWith(name: 'Feelings').name, 'Feelings');
    });
  });

  group('UserPairProgress', () {
    test('supports JSON round-trip, accuracy, needsReview, and copyWith', () {
      final timestamp = DateTime.utc(2026, 12, 30, 7, 0);
      final progress = UserPairProgress(
        pairId: 'pair_01',
        masteryLevel: MasteryLevel.learning,
        timesPracticed: 4,
        timesCorrect: 2,
        lastPracticedAt: timestamp,
        isBookmarked: true,
        personalNote: 'Use shrink for size or budget.',
      );

      expect(progress.accuracy, 0.5);
      expect(progress.needsReview, isTrue);
      expect(UserPairProgress.fromJson(progress.toJson()), equals(progress));

      final cleared = progress.copyWith(
        masteryLevel: MasteryLevel.mastered,
        clearLastPracticedAt: true,
      );
      expect(cleared.lastPracticedAt, isNull);
      expect(cleared.masteryLevel, MasteryLevel.mastered);
    });
  });

  group('PracticeSession', () {
    test('supports immutable missedPairIds, JSON round-trip, and accuracy', () {
      final completedAt = DateTime.utc(2026, 12, 30, 8, 15);
      final mutableMissed = ['pair_02', 'pair_05'];
      final session = PracticeSession(
        id: 'sess_01',
        topicId: 'daily',
        mode: PracticeMode.contextQuiz,
        score: 8,
        total: 10,
        missedPairIds: mutableMissed,
        completedAt: completedAt,
      );

      mutableMissed.add('pair_09');
      expect(session.missedPairIds, ['pair_02', 'pair_05']);
      expect(() => session.missedPairIds.add('pair_10'), throwsUnsupportedError);
      expect(session.accuracy, 0.8);
      expect(PracticeSession.fromJson(session.toJson()), equals(session));

      final mixed = session.copyWith(clearTopicId: true);
      expect(mixed.topicId, isNull);
    });
  });

  group('AppSettings', () {
    test('supports JSON round-trip, copyWith, and safe defaults', () {
      const settings = AppSettings(
        themeMode: ThemeMode.dark,
        dailyGoal: 15,
        largeText: true,
        highContrast: true,
        onboardingDone: true,
      );

      expect(AppSettings.fromJson(settings.toJson()), equals(settings));
      expect(settings.copyWith(dailyGoal: 20).dailyGoal, 20);

      final fallback = AppSettings.fromJson({
        'themeMode': 'invalid',
        'dailyGoal': 0,
      });
      expect(fallback.themeMode, ThemeMode.system);
      expect(fallback.dailyGoal, 10);
    });
  });
}
