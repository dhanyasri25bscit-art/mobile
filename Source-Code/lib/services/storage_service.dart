import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Persisted daily practice streak state with calendar-day tracking.
@immutable
class StreakData {
  StreakData({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastActiveDate,
    this.practicedTodayCount = 0,
    List<String> recentActiveDates = const [],
  }) : recentActiveDates = List<String>.unmodifiable(recentActiveDates);

  static final StreakData empty = StreakData();

  final int currentStreak;
  final int longestStreak;

  /// Normalized ISO date string (`YYYY-MM-DD`) in local time.
  final String? lastActiveDate;
  final int practicedTodayCount;

  /// Distinct normalized `YYYY-MM-DD` dates with completed practice activity.
  final List<String> recentActiveDates;

  StreakData copyWith({
    int? currentStreak,
    int? longestStreak,
    String? lastActiveDate,
    bool clearLastActiveDate = false,
    int? practicedTodayCount,
    List<String>? recentActiveDates,
  }) {
    return StreakData(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActiveDate:
          clearLastActiveDate ? null : (lastActiveDate ?? this.lastActiveDate),
      practicedTodayCount: practicedTodayCount ?? this.practicedTodayCount,
      recentActiveDates: recentActiveDates ?? this.recentActiveDates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastActiveDate': lastActiveDate,
      'practicedTodayCount': practicedTodayCount,
      'recentActiveDates': recentActiveDates,
    };
  }

  factory StreakData.fromJson(Map<String, dynamic> json) {
    final rawDates = json['recentActiveDates'];
    final current = (json['currentStreak'] as num?)?.toInt() ?? 0;
    final longest = (json['longestStreak'] as num?)?.toInt() ?? 0;
    final todayCount = (json['practicedTodayCount'] as num?)?.toInt() ?? 0;

    return StreakData(
      currentStreak: current < 0 ? 0 : current,
      longestStreak: longest < 0 ? 0 : longest,
      lastActiveDate: json['lastActiveDate'] is String
          ? json['lastActiveDate'] as String
          : null,
      practicedTodayCount: todayCount < 0 ? 0 : todayCount,
      recentActiveDates: rawDates is List
          ? rawDates.whereType<String>().toList()
          : const [],
    );
  }

  /// Normalizes a [DateTime] to a local calendar key (`YYYY-MM-DD`).
  static String dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Records [completedCount] practiced pairs on [date] and returns updated streak data.
  StreakData recordActivity({
    required DateTime date,
    int completedCount = 1,
    int maxRecentDays = 30,
  }) {
    final todayKey = dateKey(date);
    final increment = completedCount < 0 ? 0 : completedCount;

    int nextCurrent = currentStreak;
    int nextTodayCount = practicedTodayCount;

    if (lastActiveDate == todayKey) {
      nextTodayCount += increment;
      if (nextCurrent == 0) nextCurrent = 1;
    } else if (lastActiveDate != null && _isYesterday(lastActiveDate!, date)) {
      nextCurrent = currentStreak + 1;
      nextTodayCount = increment;
    } else {
      nextCurrent = 1;
      nextTodayCount = increment;
    }

    final nextLongest = nextCurrent > longestStreak ? nextCurrent : longestStreak;
    final updatedDates = <String>{...recentActiveDates, todayKey}.toList()..sort();
    final trimmedDates = updatedDates.length > maxRecentDays
        ? updatedDates.sublist(updatedDates.length - maxRecentDays)
        : updatedDates;

    return StreakData(
      currentStreak: nextCurrent,
      longestStreak: nextLongest,
      lastActiveDate: todayKey,
      practicedTodayCount: nextTodayCount,
      recentActiveDates: trimmedDates,
    );
  }

  static bool _isYesterday(String previousKey, DateTime current) {
    final yesterday = DateTime(current.year, current.month, current.day)
        .subtract(const Duration(days: 1));
    return previousKey == dateKey(yesterday);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StreakData &&
        other.currentStreak == currentStreak &&
        other.longestStreak == longestStreak &&
        other.lastActiveDate == lastActiveDate &&
        other.practicedTodayCount == practicedTodayCount &&
        listEquals(other.recentActiveDates, recentActiveDates);
  }

  @override
  int get hashCode => Object.hash(
        currentStreak,
        longestStreak,
        lastActiveDate,
        practicedTodayCount,
        Object.hashAll(recentActiveDates),
      );
}

/// Local persistence wrapper backed by `shared_preferences`.
/// All readers degrade gracefully on missing, malformed, or unexpected JSON.
class StorageService {
  StorageService(this._prefs);

  static const String pairProgressKey = 'antora_pair_progress_v1';
  static const String customPairsKey = 'antora_custom_pairs_v1';
  static const String practiceHistoryKey = 'antora_practice_history_v1';
  static const String streakDataKey = 'antora_streak_data_v1';
  static const String appSettingsKey = 'antora_app_settings_v1';

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // ── Bookmarks, personal notes & mastery progress ──────────────────────────

  Map<String, UserPairProgress> loadPairProgress() {
    final decoded = _decodeJsonMap(pairProgressKey);
    if (decoded == null) return {};

    final result = <String, UserPairProgress>{};
    decoded.forEach((key, value) {
      if (value is Map) {
        try {
          final progress = UserPairProgress.fromJson(
            Map<String, dynamic>.from(value),
          );
          if (progress.pairId.isNotEmpty) {
            result[progress.pairId] = progress;
          } else if (key.isNotEmpty) {
            result[key] = progress.copyWith(pairId: key);
          }
        } catch (_) {
          // Skip corrupted entry and keep remaining valid progress records.
        }
      }
    });
    return result;
  }

  Future<bool> savePairProgress(Map<String, UserPairProgress> progressMap) {
    final encoded = jsonEncode(
      progressMap.map((key, value) => MapEntry(key, value.toJson())),
    );
    return _prefs.setString(pairProgressKey, encoded);
  }

  // ── Custom user-created antonym pairs ─────────────────────────────────────

  List<AntonymPair> loadCustomPairs() {
    final decoded = _decodeJsonList(customPairsKey);
    if (decoded == null) return const [];

    final result = <AntonymPair>[];
    for (final item in decoded) {
      if (item is Map) {
        try {
          final pair = AntonymPair.fromJson(Map<String, dynamic>.from(item));
          if (pair.id.isNotEmpty &&
              pair.word.trim().isNotEmpty &&
              pair.antonym.trim().isNotEmpty) {
            result.add(pair.copyWith(isCustom: true));
          }
        } catch (_) {
          // Skip malformed custom pair entry.
        }
      }
    }
    return result;
  }

  Future<bool> saveCustomPairs(List<AntonymPair> pairs) {
    final encoded = jsonEncode(pairs.map((pair) => pair.toJson()).toList());
    return _prefs.setString(customPairsKey, encoded);
  }

  // ── Practice session history ──────────────────────────────────────────────

  List<PracticeSession> loadPracticeHistory() {
    final decoded = _decodeJsonList(practiceHistoryKey);
    if (decoded == null) return const [];

    final result = <PracticeSession>[];
    for (final item in decoded) {
      if (item is Map) {
        try {
          final session = PracticeSession.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (session.id.isNotEmpty) {
            result.add(session);
          }
        } catch (_) {
          // Skip malformed session entry.
        }
      }
    }
    return result;
  }

  Future<bool> savePracticeHistory(List<PracticeSession> sessions) {
    final encoded =
        jsonEncode(sessions.map((session) => session.toJson()).toList());
    return _prefs.setString(practiceHistoryKey, encoded);
  }

  // ── Daily streak data ─────────────────────────────────────────────────────

  StreakData loadStreakData() {
    final decoded = _decodeJsonMap(streakDataKey);
    if (decoded == null) return StreakData.empty;

    try {
      return StreakData.fromJson(decoded);
    } catch (_) {
      return StreakData.empty;
    }
  }

  Future<bool> saveStreakData(StreakData data) {
    return _prefs.setString(streakDataKey, jsonEncode(data.toJson()));
  }

  // ── App settings ──────────────────────────────────────────────────────────

  AppSettings loadSettings() {
    final decoded = _decodeJsonMap(appSettingsKey);
    if (decoded == null) return AppSettings.defaults;

    try {
      return AppSettings.fromJson(decoded);
    } catch (_) {
      return AppSettings.defaults;
    }
  }

  Future<bool> saveSettings(AppSettings settings) {
    return _prefs.setString(appSettingsKey, jsonEncode(settings.toJson()));
  }

  // ── Reset helpers ─────────────────────────────────────────────────────────

  /// Clears mastery progress, practice history, and streak stats while keeping
  /// app settings and optional custom pairs intact.
  Future<void> resetProgress({bool includeCustomPairs = false}) async {
    await _prefs.remove(pairProgressKey);
    await _prefs.remove(practiceHistoryKey);
    await _prefs.remove(streakDataKey);
    if (includeCustomPairs) {
      await _prefs.remove(customPairsKey);
    }
  }

  /// Removes all Antora-managed keys from local storage.
  Future<void> clearAll() async {
    await resetProgress(includeCustomPairs: true);
    await _prefs.remove(appSettingsKey);
  }

  // ── Safe JSON decoding helpers ────────────────────────────────────────────

  Map<String, dynamic>? _decodeJsonMap(String key) {
    final raw = _prefs.get(key);
    if (raw is! String || raw.trim().isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // Corrupted JSON falls back cleanly to null.
    }
    return null;
  }

  List<dynamic>? _decodeJsonList(String key) {
    final raw = _prefs.get(key);
    if (raw is! String || raw.trim().isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded;
      }
    } catch (_) {
      // Corrupted JSON falls back cleanly to null.
    }
    return null;
  }
}
