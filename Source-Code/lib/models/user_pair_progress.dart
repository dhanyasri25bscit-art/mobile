import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
class UserPairProgress {
  const UserPairProgress({
    required this.pairId,
    this.masteryLevel = MasteryLevel.newPair,
    this.timesPracticed = 0,
    this.timesCorrect = 0,
    this.lastPracticedAt,
    this.isBookmarked = false,
    this.personalNote = '',
  });

  final String pairId;
  final MasteryLevel masteryLevel;
  final int timesPracticed;
  final int timesCorrect;
  final DateTime? lastPracticedAt;
  final bool isBookmarked;
  final String personalNote;

  double get accuracy =>
      timesPracticed == 0 ? 0 : (timesCorrect / timesPracticed).clamp(0, 1);

  bool get needsReview =>
      masteryLevel == MasteryLevel.learning ||
      (timesPracticed > 0 && accuracy < 0.7);

  UserPairProgress copyWith({
    String? pairId,
    MasteryLevel? masteryLevel,
    int? timesPracticed,
    int? timesCorrect,
    DateTime? lastPracticedAt,
    bool clearLastPracticedAt = false,
    bool? isBookmarked,
    String? personalNote,
  }) {
    return UserPairProgress(
      pairId: pairId ?? this.pairId,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      timesPracticed: timesPracticed ?? this.timesPracticed,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      lastPracticedAt:
          clearLastPracticedAt ? null : (lastPracticedAt ?? this.lastPracticedAt),
      isBookmarked: isBookmarked ?? this.isBookmarked,
      personalNote: personalNote ?? this.personalNote,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pairId': pairId,
      'masteryLevel': masteryLevel.name,
      'timesPracticed': timesPracticed,
      'timesCorrect': timesCorrect,
      'lastPracticedAt': lastPracticedAt?.toIso8601String(),
      'isBookmarked': isBookmarked,
      'personalNote': personalNote,
    };
  }

  factory UserPairProgress.fromJson(Map<String, dynamic> json) {
    final rawDate = json['lastPracticedAt'];
    return UserPairProgress(
      pairId: json['pairId'] as String? ?? '',
      masteryLevel: MasteryLevel.fromJson(json['masteryLevel']),
      timesPracticed: (json['timesPracticed'] as num?)?.toInt() ?? 0,
      timesCorrect: (json['timesCorrect'] as num?)?.toInt() ?? 0,
      lastPracticedAt: rawDate is String ? DateTime.tryParse(rawDate) : null,
      isBookmarked: json['isBookmarked'] as bool? ?? false,
      personalNote: json['personalNote'] as String? ?? '',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserPairProgress &&
        other.pairId == pairId &&
        other.masteryLevel == masteryLevel &&
        other.timesPracticed == timesPracticed &&
        other.timesCorrect == timesCorrect &&
        other.lastPracticedAt == lastPracticedAt &&
        other.isBookmarked == isBookmarked &&
        other.personalNote == personalNote;
  }

  @override
  int get hashCode => Object.hash(
        pairId,
        masteryLevel,
        timesPracticed,
        timesCorrect,
        lastPracticedAt,
        isBookmarked,
        personalNote,
      );

  @override
  String toString() =>
      'UserPairProgress($pairId: ${masteryLevel.name}, $timesCorrect/$timesPracticed)';
}
