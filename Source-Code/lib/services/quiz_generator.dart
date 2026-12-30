import 'dart:math';

import '../models/models.dart';

enum QuizQuestionType {
  oppositeChoice('Opposite Choice'),
  contextFillBlank('Fill in the Blank');

  const QuizQuestionType(this.label);

  final String label;
}

class QuizQuestion {
  QuizQuestion({
    required this.pair,
    required this.type,
    required this.prompt,
    required this.correctAnswer,
    required List<String> options,
    required this.hint,
    required this.explanation,
    this.sentenceWithBlank,
    this.referenceCue,
  }) : options = List<String>.unmodifiable(options);

  final AntonymPair pair;
  final QuizQuestionType type;
  final String prompt;
  final String correctAnswer;
  final List<String> options;
  final String hint;
  final String explanation;
  final String? sentenceWithBlank;
  final String? referenceCue;
}

/// Generates a mix of multiple-choice opposite questions and everyday sentence
/// fill-in-the-blank questions with smart distractors.
class QuizGenerator {
  QuizGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<QuizQuestion> generateQuestions({
    required List<AntonymPair> targetPairs,
    required List<AntonymPair> poolPairs,
    int optionCount = 4,
  }) {
    if (targetPairs.isEmpty) return const [];

    final questions = <QuizQuestion>[];
    final safeOptionCount = optionCount < 2 ? 2 : optionCount;

    for (var i = 0; i < targetPairs.length; i++) {
      final pair = targetPairs[i];
      final preferBlank = i.isOdd;

      QuizQuestion? question;
      if (preferBlank) {
        question = _buildFillInBlank(pair, poolPairs, safeOptionCount);
      }
      question ??= _buildOppositeChoice(
        pair,
        poolPairs,
        safeOptionCount,
        askForWord: i % 4 == 2,
      );
      questions.add(question);
    }

    return questions;
  }

  QuizQuestion _buildOppositeChoice(
    AntonymPair pair,
    List<AntonymPair> poolPairs,
    int optionCount, {
    required bool askForWord,
  }) {
    final cueWord = askForWord ? pair.antonym : pair.word;
    final correctAnswer = askForWord ? pair.word : pair.antonym;
    final options = _buildOptions(
      pair: pair,
      correctAnswer: correctAnswer,
      avoidWord: cueWord,
      poolPairs: poolPairs,
      optionCount: optionCount,
      pickWordField: askForWord,
    );

    return QuizQuestion(
      pair: pair,
      type: QuizQuestionType.oppositeChoice,
      prompt: 'Choose the opposite of “$cueWord”',
      referenceCue: cueWord,
      correctAnswer: correctAnswer,
      options: options,
      hint: pair.simpleExplanation,
      explanation:
          '“${pair.word}” and “${pair.antonym}” are opposites. ${pair.simpleExplanation}',
    );
  }

  QuizQuestion? _buildFillInBlank(
    AntonymPair pair,
    List<AntonymPair> poolPairs,
    int optionCount,
  ) {
    final useAntonymSentence = _random.nextBool();
    final primaryTarget = useAntonymSentence ? pair.antonym : pair.word;
    final primarySentence =
        useAntonymSentence ? pair.antonymExample : pair.wordExample;
    final cue = useAntonymSentence ? pair.word : pair.antonym;

    var blanked = _maskWord(primarySentence, primaryTarget);
    var target = primaryTarget;
    var contrastCue = cue;

    if (blanked == null) {
      final fallbackTarget = useAntonymSentence ? pair.word : pair.antonym;
      final fallbackSentence =
          useAntonymSentence ? pair.wordExample : pair.antonymExample;
      blanked = _maskWord(fallbackSentence, fallbackTarget);
      if (blanked == null) return null;
      target = fallbackTarget;
      contrastCue = useAntonymSentence ? pair.antonym : pair.word;
    }

    final options = _buildOptions(
      pair: pair,
      correctAnswer: target,
      avoidWord: contrastCue,
      poolPairs: poolPairs,
      optionCount: optionCount,
      pickWordField: target == pair.word,
    );

    return QuizQuestion(
      pair: pair,
      type: QuizQuestionType.contextFillBlank,
      prompt: 'Complete the sentence with the opposite of “$contrastCue”',
      sentenceWithBlank: blanked,
      referenceCue: contrastCue,
      correctAnswer: target,
      options: options,
      hint: pair.simpleExplanation,
      explanation:
          'In this context, “$target” contrasts with “$contrastCue”. ${pair.simpleExplanation}',
    );
  }

  String? _maskWord(String sentence, String target) {
    final trimmed = target.trim();
    if (trimmed.isEmpty) return null;
    final pattern = RegExp(
      '\\b${RegExp.escape(trimmed)}\\b',
      caseSensitive: false,
    );
    if (!pattern.hasMatch(sentence)) return null;
    return sentence.replaceFirst(pattern, '________');
  }

  List<String> _buildOptions({
    required AntonymPair pair,
    required String correctAnswer,
    required String avoidWord,
    required List<AntonymPair> poolPairs,
    required int optionCount,
    required bool pickWordField,
  }) {
    final usedLower = <String>{
      correctAnswer.toLowerCase(),
      avoidWord.toLowerCase(),
    };
    final distractors = <String>[];

    // Priority 1: same topic + same part of speech.
    // Priority 2: same part of speech.
    // Priority 3: any remaining pair.
    final sameTopicAndPos = poolPairs.where(
      (p) =>
          p.id != pair.id &&
          p.topicId == pair.topicId &&
          p.partOfSpeech == pair.partOfSpeech,
    );
    final samePos = poolPairs.where(
      (p) => p.id != pair.id && p.partOfSpeech == pair.partOfSpeech,
    );
    final others = poolPairs.where((p) => p.id != pair.id);

    for (final bucket in [sameTopicAndPos, samePos, others]) {
      final shuffled = bucket.toList()..shuffle(_random);
      for (final candidate in shuffled) {
        if (distractors.length >= optionCount - 1) break;
        final choice = pickWordField ? candidate.word : candidate.antonym;
        final lower = choice.toLowerCase();
        if (choice.trim().isNotEmpty && usedLower.add(lower)) {
          distractors.add(choice);
        }
      }
      if (distractors.length >= optionCount - 1) break;
    }

    final options = <String>[correctAnswer, ...distractors]..shuffle(_random);
    return options;
  }
}
