import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
class PracticeSession {
  PracticeSession({
    required this.id,
    this.topicId,
    required this.mode,
    required this.score,
    required this.total,
    List<String> missedPairIds = const [],
    required this.completedAt,
  }) : missedPairIds = List<String>.unmodifiable(missedPairIds);

  final String id;

  /// Null indicates a mixed session across all topics or a saved/review scope.
  final String? topicId;
  final PracticeMode mode;
  final int score;
  final int total;
  final List<String> missedPairIds;
  final DateTime completedAt;

  double get accuracy => total == 0 ? 0 : (score / total).clamp(0, 1);

  PracticeSession copyWith({
    String? id,
    String? topicId,
    bool clearTopicId = false,
    PracticeMode? mode,
    int? score,
    int? total,
    List<String>? missedPairIds,
    DateTime? completedAt,
  }) {
    return PracticeSession(
      id: id ?? this.id,
      topicId: clearTopicId ? null : (topicId ?? this.topicId),
      mode: mode ?? this.mode,
      score: score ?? this.score,
      total: total ?? this.total,
      missedPairIds: missedPairIds ?? this.missedPairIds,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topicId': topicId,
      'mode': mode.name,
      'score': score,
      'total': total,
      'missedPairIds': missedPairIds,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory PracticeSession.fromJson(Map<String, dynamic> json) {
    final rawMissed = json['missedPairIds'];
    final rawDate = json['completedAt'];
    return PracticeSession(
      id: json['id'] as String? ?? '',
      topicId: json['topicId'] as String?,
      mode: PracticeMode.fromJson(json['mode']),
      score: (json['score'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      missedPairIds: rawMissed is List
          ? rawMissed.whereType<String>().toList()
          : const [],
      completedAt: (rawDate is String ? DateTime.tryParse(rawDate) : null) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PracticeSession &&
        other.id == id &&
        other.topicId == topicId &&
        other.mode == mode &&
        other.score == score &&
        other.total == total &&
        listEquals(other.missedPairIds, missedPairIds) &&
        other.completedAt == completedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        topicId,
        mode,
        score,
        total,
        Object.hashAll(missedPairIds),
        completedAt,
      );

  @override
  String toString() =>
      'PracticeSession($id: ${mode.name} $score/$total)';
}
