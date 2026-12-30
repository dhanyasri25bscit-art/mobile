import 'package:material_ui/material_ui.dart';

import '../data/antora_seed_data.dart';
import '../models/models.dart';
import '../services/storage_service.dart';

/// Central state controller for Antora using Flutter's built-in [ChangeNotifier].
/// Combines curated seed data with locally persisted user state.
class AntoraController extends ChangeNotifier {
  AntoraController({
    this._storage,
    DateTime Function()? clock,
    List<AntonymTopic> seedTopics = AntoraSeedData.topics,
    List<AntonymPair> seedPairs = AntoraSeedData.pairs,
  })  : _clock = clock ?? DateTime.now,
        _topics = List<AntonymTopic>.unmodifiable(seedTopics),
        _seedPairs = List<AntonymPair>.unmodifiable(seedPairs);

  StorageService? _storage;
  final DateTime Function() _clock;
  final List<AntonymTopic> _topics;
  final List<AntonymPair> _seedPairs;

  bool _isLoaded = false;
  int _idCounter = 0;

  Map<String, UserPairProgress> _progressMap = {};
  List<AntonymPair> _customPairs = [];
  List<PracticeSession> _practiceHistory = [];
  StreakData _streak = StreakData.empty;
  AppSettings _settings = AppSettings.defaults;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  bool get isLoaded => _isLoaded;

  Future<void> load() async {
    final storage = _storage ??= await StorageService.create();
    _progressMap = storage.loadPairProgress();
    _customPairs = List<AntonymPair>.from(storage.loadCustomPairs());
    _practiceHistory = List<PracticeSession>.from(storage.loadPracticeHistory())
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    _streak = storage.loadStreakData();
    _settings = storage.loadSettings();
    _isLoaded = true;
    notifyListeners();
  }

  // ── Raw & derived collections ─────────────────────────────────────────────

  List<AntonymTopic> get topics => _topics;

  List<AntonymPair> get customPairs => List<AntonymPair>.unmodifiable(_customPairs);

  List<AntonymPair> get allPairs =>
      List<AntonymPair>.unmodifiable([..._seedPairs, ..._customPairs]);

  Map<String, UserPairProgress> get progressMap =>
      Map<String, UserPairProgress>.unmodifiable(_progressMap);

  List<PracticeSession> get practiceHistory =>
      List<PracticeSession>.unmodifiable(_practiceHistory);

  StreakData get streak => _streak;

  AppSettings get settings => _settings;

  UserPairProgress progressFor(String pairId) =>
      _progressMap[pairId] ?? UserPairProgress(pairId: pairId);

  List<AntonymPair> pairsForTopic(String topicId) =>
      allPairs.where((pair) => pair.topicId == topicId).toList(growable: false);

  AntonymTopic? topicById(String topicId) {
    for (final topic in _topics) {
      if (topic.id == topicId) return topic;
    }
    return null;
  }

  AntonymPair? pairById(String pairId) {
    for (final pair in allPairs) {
      if (pair.id == pairId) return pair;
    }
    return null;
  }

  // ── Computed metrics & smart selectors ────────────────────────────────────

  int get masteredCount => allPairs
      .where((pair) => progressFor(pair.id).masteryLevel == MasteryLevel.mastered)
      .length;

  int get learningCount => allPairs
      .where((pair) => progressFor(pair.id).masteryLevel == MasteryLevel.learning)
      .length;

  int topicMasteredCount(String topicId) => pairsForTopic(topicId)
      .where((pair) => progressFor(pair.id).masteryLevel == MasteryLevel.mastered)
      .length;

  double topicCompletion(String topicId) {
    final topicPairs = pairsForTopic(topicId);
    if (topicPairs.isEmpty) return 0;
    return topicMasteredCount(topicId) / topicPairs.length;
  }

  List<AntonymPair> get bookmarkedPairs => allPairs
      .where((pair) => progressFor(pair.id).isBookmarked)
      .toList(growable: false);

  List<AntonymPair> get notedPairs => allPairs
      .where((pair) => progressFor(pair.id).personalNote.trim().isNotEmpty)
      .toList(growable: false);

  List<AntonymPair> get weakPairs => allPairs
      .where((pair) => progressFor(pair.id).needsReview)
      .toList(growable: false);

  int get todayPracticeCount {
    final todayKey = StreakData.dateKey(_clock());
    return _streak.lastActiveDate == todayKey ? _streak.practicedTodayCount : 0;
  }

  int get streakDays {
    final now = _clock();
    final todayKey = StreakData.dateKey(now);
    final yesterdayKey = StreakData.dateKey(
      DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1)),
    );
    if (_streak.lastActiveDate == todayKey ||
        _streak.lastActiveDate == yesterdayKey) {
      return _streak.currentStreak;
    }
    return 0;
  }

  int get longestStreak => _streak.longestStreak;

  /// Deterministic Pair of the Day that stays stable across restarts on the same date.
  AntonymPair? get pairOfTheDay {
    final pairs = allPairs;
    if (pairs.isEmpty) return null;
    final now = _clock();
    final dayNumber = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(2026, 1, 1))
        .inDays;
    final index = ((dayNumber % pairs.length) + pairs.length) % pairs.length;
    return pairs[index];
  }

  // ── Async mutators ────────────────────────────────────────────────────────

  Future<void> toggleBookmark(String pairId) async {
    final current = progressFor(pairId);
    _progressMap[pairId] = current.copyWith(isBookmarked: !current.isBookmarked);
    notifyListeners();
    await _persistProgress();
  }

  Future<void> savePersonalNote(String pairId, String note) async {
    final current = progressFor(pairId);
    _progressMap[pairId] = current.copyWith(personalNote: note.trim());
    notifyListeners();
    await _persistProgress();
  }

  Future<void> setMasteryLevel(String pairId, MasteryLevel level) async {
    final current = progressFor(pairId);
    _progressMap[pairId] = current.copyWith(
      masteryLevel: level,
      lastPracticedAt: _clock(),
    );
    notifyListeners();
    await _persistProgress();
  }

  Future<void> recordPairAttempt(
    String pairId, {
    required bool isCorrect,
  }) async {
    final now = _clock();
    _applyAttempt(pairId, isCorrect: isCorrect, timestamp: now);
    _streak = _streak.recordActivity(date: now, completedCount: 1);
    notifyListeners();
    await Future.wait([_persistProgress(), _persistStreak()]);
  }

  Future<PracticeSession> recordPracticeSession({
    required PracticeMode mode,
    required List<String> practicedPairIds,
    required List<String> missedPairIds,
    String? topicId,
  }) async {
    final now = _clock();
    final missedSet = missedPairIds.toSet();
    final uniquePracticed = practicedPairIds.toList(growable: false);
    final total = uniquePracticed.length;
    final score = (total - missedSet.intersection(uniquePracticed.toSet()).length)
        .clamp(0, total);

    for (final pairId in uniquePracticed) {
      _applyAttempt(
        pairId,
        isCorrect: !missedSet.contains(pairId),
        timestamp: now,
      );
    }

    final session = PracticeSession(
      id: _generateId('sess', now),
      topicId: topicId,
      mode: mode,
      score: score,
      total: total,
      missedPairIds: missedSet.toList(growable: false),
      completedAt: now,
    );

    _practiceHistory = [session, ..._practiceHistory];
    _streak = _streak.recordActivity(date: now, completedCount: total);
    notifyListeners();

    await Future.wait([
      _persistProgress(),
      _persistHistory(),
      _persistStreak(),
    ]);
    return session;
  }

  Future<AntonymPair> addCustomPair(AntonymPair pair) async {
    final now = _clock();
    final normalized = pair.copyWith(
      id: pair.id.trim().isEmpty ? _generateId('custom', now) : pair.id.trim(),
      word: pair.word.trim(),
      antonym: pair.antonym.trim(),
      simpleExplanation: pair.simpleExplanation.trim(),
      wordExample: pair.wordExample.trim(),
      antonymExample: pair.antonymExample.trim(),
      nuanceNotes: pair.nuanceNotes.trim(),
      isCustom: true,
    );
    _customPairs = [..._customPairs, normalized];
    notifyListeners();
    await _persistCustomPairs();
    return normalized;
  }

  Future<void> updateCustomPair(AntonymPair updatedPair) async {
    final index = _customPairs.indexWhere((pair) => pair.id == updatedPair.id);
    if (index == -1) return;
    final next = List<AntonymPair>.from(_customPairs);
    next[index] = updatedPair.copyWith(
      word: updatedPair.word.trim(),
      antonym: updatedPair.antonym.trim(),
      simpleExplanation: updatedPair.simpleExplanation.trim(),
      wordExample: updatedPair.wordExample.trim(),
      antonymExample: updatedPair.antonymExample.trim(),
      nuanceNotes: updatedPair.nuanceNotes.trim(),
      isCustom: true,
    );
    _customPairs = next;
    notifyListeners();
    await _persistCustomPairs();
  }

  Future<void> deleteCustomPair(String pairId) async {
    _customPairs = _customPairs.where((pair) => pair.id != pairId).toList();
    _progressMap.remove(pairId);
    notifyListeners();
    await Future.wait([_persistCustomPairs(), _persistProgress()]);
  }

  Future<void> updateSettings(AppSettings nextSettings) async {
    _settings = nextSettings;
    notifyListeners();
    await _persistSettings();
  }

  Future<void> resetProgress({bool includeCustomPairs = false}) async {
    _progressMap = {};
    _practiceHistory = [];
    _streak = StreakData.empty;
    if (includeCustomPairs) {
      _customPairs = [];
    }
    notifyListeners();

    final storage = _storage;
    if (storage != null) {
      await storage.resetProgress(includeCustomPairs: includeCustomPairs);
    }
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  void _applyAttempt(
    String pairId, {
    required bool isCorrect,
    required DateTime timestamp,
  }) {
    final current = progressFor(pairId);
    final practiced = current.timesPracticed + 1;
    final correct = current.timesCorrect + (isCorrect ? 1 : 0);
    final accuracy = practiced == 0 ? 0.0 : correct / practiced;

    final nextMastery = (!isCorrect)
        ? MasteryLevel.learning
        : (practiced >= 2 && accuracy >= 0.8)
            ? MasteryLevel.mastered
            : MasteryLevel.learning;

    _progressMap[pairId] = current.copyWith(
      masteryLevel: nextMastery,
      timesPracticed: practiced,
      timesCorrect: correct,
      lastPracticedAt: timestamp,
    );
  }

  String _generateId(String prefix, DateTime now) {
    _idCounter += 1;
    return '${prefix}_${now.microsecondsSinceEpoch}_$_idCounter';
  }

  Future<void> _persistProgress() async {
    final storage = _storage;
    if (storage != null) {
      await storage.savePairProgress(_progressMap);
    }
  }

  Future<void> _persistCustomPairs() async {
    final storage = _storage;
    if (storage != null) {
      await storage.saveCustomPairs(_customPairs);
    }
  }

  Future<void> _persistHistory() async {
    final storage = _storage;
    if (storage != null) {
      await storage.savePracticeHistory(_practiceHistory);
    }
  }

  Future<void> _persistStreak() async {
    final storage = _storage;
    if (storage != null) {
      await storage.saveStreakData(_streak);
    }
  }

  Future<void> _persistSettings() async {
    final storage = _storage;
    if (storage != null) {
      await storage.saveSettings(_settings);
    }
  }
}

/// Zero-dependency [InheritedNotifier] exposing [AntoraController] down the widget tree.
class AntoraScope extends InheritedNotifier<AntoraController> {
  const AntoraScope({
    super.key,
    required AntoraController controller,
    required super.child,
  }) : super(notifier: controller);

  static AntoraController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AntoraScope>();
    assert(scope != null, 'AntoraScope not found in widget tree.');
    return scope!.notifier!;
  }

  static AntoraController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AntoraScope>()
        ?.notifier;
  }
}
