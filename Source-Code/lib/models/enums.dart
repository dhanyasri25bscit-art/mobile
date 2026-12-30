enum PartOfSpeech {
  noun('Noun'),
  verb('Verb'),
  adjective('Adjective'),
  adverb('Adverb'),
  preposition('Preposition');

  const PartOfSpeech(this.label);

  final String label;

  static PartOfSpeech fromJson(Object? value) {
    return PartOfSpeech.values.firstWhere(
      (item) => item.name == value,
      orElse: () => PartOfSpeech.adjective,
    );
  }
}

enum DifficultyLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  const DifficultyLevel(this.label);

  final String label;

  static DifficultyLevel fromJson(Object? value) {
    return DifficultyLevel.values.firstWhere(
      (item) => item.name == value,
      orElse: () => DifficultyLevel.beginner,
    );
  }
}

enum MasteryLevel {
  newPair('New'),
  learning('Learning'),
  mastered('Mastered');

  const MasteryLevel(this.label);

  final String label;

  static MasteryLevel fromJson(Object? value) {
    return MasteryLevel.values.firstWhere(
      (item) => item.name == value,
      orElse: () => MasteryLevel.newPair,
    );
  }
}

enum PracticeMode {
  contextQuiz('Context Quiz'),
  matchOpposites('Match Opposites'),
  flashcards('Flashcards');

  const PracticeMode(this.label);

  final String label;

  static PracticeMode fromJson(Object? value) {
    return PracticeMode.values.firstWhere(
      (item) => item.name == value,
      orElse: () => PracticeMode.contextQuiz,
    );
  }
}
