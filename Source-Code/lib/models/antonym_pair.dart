import 'package:flutter/foundation.dart';

import 'enums.dart';

@immutable
class AntonymPair {
  const AntonymPair({
    required this.id,
    required this.word,
    required this.antonym,
    required this.partOfSpeech,
    required this.topicId,
    required this.difficulty,
    required this.simpleExplanation,
    required this.wordExample,
    required this.antonymExample,
    this.nuanceNotes = '',
    this.isGradable = false,
    this.commonPrefix,
    this.isCustom = false,
  });

  final String id;
  final String word;
  final String antonym;
  final PartOfSpeech partOfSpeech;
  final String topicId;
  final DifficultyLevel difficulty;
  final String simpleExplanation;
  final String wordExample;
  final String antonymExample;
  final String nuanceNotes;
  final bool isGradable;
  final String? commonPrefix;
  final bool isCustom;

  AntonymPair copyWith({
    String? id,
    String? word,
    String? antonym,
    PartOfSpeech? partOfSpeech,
    String? topicId,
    DifficultyLevel? difficulty,
    String? simpleExplanation,
    String? wordExample,
    String? antonymExample,
    String? nuanceNotes,
    bool? isGradable,
    String? commonPrefix,
    bool clearCommonPrefix = false,
    bool? isCustom,
  }) {
    return AntonymPair(
      id: id ?? this.id,
      word: word ?? this.word,
      antonym: antonym ?? this.antonym,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      topicId: topicId ?? this.topicId,
      difficulty: difficulty ?? this.difficulty,
      simpleExplanation: simpleExplanation ?? this.simpleExplanation,
      wordExample: wordExample ?? this.wordExample,
      antonymExample: antonymExample ?? this.antonymExample,
      nuanceNotes: nuanceNotes ?? this.nuanceNotes,
      isGradable: isGradable ?? this.isGradable,
      commonPrefix: clearCommonPrefix ? null : (commonPrefix ?? this.commonPrefix),
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'antonym': antonym,
      'partOfSpeech': partOfSpeech.name,
      'topicId': topicId,
      'difficulty': difficulty.name,
      'simpleExplanation': simpleExplanation,
      'wordExample': wordExample,
      'antonymExample': antonymExample,
      'nuanceNotes': nuanceNotes,
      'isGradable': isGradable,
      'commonPrefix': commonPrefix,
      'isCustom': isCustom,
    };
  }

  factory AntonymPair.fromJson(Map<String, dynamic> json) {
    return AntonymPair(
      id: json['id'] as String? ?? '',
      word: json['word'] as String? ?? '',
      antonym: json['antonym'] as String? ?? '',
      partOfSpeech: PartOfSpeech.fromJson(json['partOfSpeech']),
      topicId: json['topicId'] as String? ?? '',
      difficulty: DifficultyLevel.fromJson(json['difficulty']),
      simpleExplanation: json['simpleExplanation'] as String? ?? '',
      wordExample: json['wordExample'] as String? ?? '',
      antonymExample: json['antonymExample'] as String? ?? '',
      nuanceNotes: json['nuanceNotes'] as String? ?? '',
      isGradable: json['isGradable'] as bool? ?? false,
      commonPrefix: json['commonPrefix'] as String?,
      isCustom: json['isCustom'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AntonymPair &&
        other.id == id &&
        other.word == word &&
        other.antonym == antonym &&
        other.partOfSpeech == partOfSpeech &&
        other.topicId == topicId &&
        other.difficulty == difficulty &&
        other.simpleExplanation == simpleExplanation &&
        other.wordExample == wordExample &&
        other.antonymExample == antonymExample &&
        other.nuanceNotes == nuanceNotes &&
        other.isGradable == isGradable &&
        other.commonPrefix == commonPrefix &&
        other.isCustom == isCustom;
  }

  @override
  int get hashCode => Object.hash(
        id,
        word,
        antonym,
        partOfSpeech,
        topicId,
        difficulty,
        simpleExplanation,
        wordExample,
        antonymExample,
        nuanceNotes,
        isGradable,
        commonPrefix,
        isCustom,
      );

  @override
  String toString() => 'AntonymPair($id: $word ↔ $antonym)';
}
