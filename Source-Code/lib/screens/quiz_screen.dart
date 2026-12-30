import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../services/quiz_generator.dart';
import '../theme/app_theme.dart';
import '../widgets/antonym_visualizer.dart';
import 'practice_result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.pairs,
    required this.scopeLabel,
    this.topicId,
    this.questionsOverride,
    this.onSessionFinished,
  });

  final List<AntonymPair> pairs;
  final String scopeLabel;
  final String? topicId;

  /// Optional pre-built questions for deterministic testing.
  final List<QuizQuestion>? questionsOverride;

  /// Optional callback fired with the saved [PracticeSession].
  final ValueChanged<PracticeSession>? onSessionFinished;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  bool _initialized = false;
  int _currentIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  bool _showHint = false;
  bool _saving = false;
  PracticeSession? _completedSession;
  final List<String> _missedPairIds = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      if (widget.questionsOverride != null) {
        _questions = widget.questionsOverride!;
      } else {
        final controller = AntoraScope.of(context);
        _questions = QuizGenerator().generateQuestions(
          targetPairs: widget.pairs,
          poolPairs: controller.allPairs,
        );
      }
      _initialized = true;
    }
  }

  void _selectOption(String option) {
    if (_selectedAnswer != null) return;
    final question = _questions[_currentIndex];
    final isCorrect =
        option.toLowerCase() == question.correctAnswer.toLowerCase();

    setState(() {
      _selectedAnswer = option;
      if (isCorrect) {
        _score += 1;
      } else {
        _missedPairIds.add(question.pair.id);
      }
    });
  }

  Future<void> _nextStep() async {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex += 1;
        _selectedAnswer = null;
        _showHint = false;
      });
      return;
    }

    if (_saving) return;
    setState(() => _saving = true);

    final controller = AntoraScope.of(context);
    final practicedIds = _questions.map((q) => q.pair.id).toList();
    final previouslyMastered = practicedIds
        .where((id) => controller.progressFor(id).masteryLevel == MasteryLevel.mastered)
        .toSet();

    final session = await controller.recordPracticeSession(
      mode: PracticeMode.contextQuiz,
      topicId: widget.topicId,
      practicedPairIds: practicedIds,
      missedPairIds: _missedPairIds,
    );

    if (!mounted) return;
    if (widget.onSessionFinished != null) {
      widget.onSessionFinished!(session);
      return;
    }

    final newlyMastered = practicedIds
        .where((id) =>
            !previouslyMastered.contains(id) &&
            controller.progressFor(id).masteryLevel == MasteryLevel.mastered)
        .toList(growable: false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PracticeResultScreen(
          session: session,
          scopeLabel: widget.scopeLabel,
          newlyMasteredPairIds: newlyMastered,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Context Quiz')),
        body: const Center(child: Text('No questions available for this scope.')),
      );
    }

    if (_completedSession != null) {
      return _QuickSessionSummary(
        session: _completedSession!,
        scopeLabel: widget.scopeLabel,
        onDone: () => Navigator.of(context).pop(),
      );
    }

    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final question = _questions[_currentIndex];
    final answered = _selectedAnswer != null;
    final isCorrect = answered &&
        _selectedAnswer!.toLowerCase() == question.correctAnswer.toLowerCase();
    final progressValue = (_currentIndex + (answered ? 1 : 0)) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scopeLabel),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: polarity.masteredContainer,
                  borderRadius: AppRadius.full,
                ),
                child: Text(
                  'Score $_score',
                  style: textTheme.labelMedium?.copyWith(
                    color: polarity.onMasteredContainer,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Step Progress Bar ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Step ${_currentIndex + 1} of ${_questions.length}',
                      style: textTheme.labelMedium,
                    ),
                    Text(
                      question.type.label,
                      style: textTheme.labelSmall?.copyWith(
                        color: polarity.wordAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: AppRadius.full,
                  child: LinearProgressIndicator(
                    value: progressValue.clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(polarity.wordAccent),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: ListView(
                key: ValueKey(_currentIndex),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xs,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                ),
                children: [
                  // ── Question Card ─────────────────────────────────────────
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: question.type == QuizQuestionType.contextFillBlank
                                  ? polarity.antonymContainer
                                  : polarity.wordContainer,
                              borderRadius: AppRadius.full,
                            ),
                            child: Text(
                              question.type.label.toUpperCase(),
                              style: textTheme.labelSmall?.copyWith(
                                color: question.type == QuizQuestionType.contextFillBlank
                                    ? polarity.antonymAccent
                                    : polarity.wordAccent,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(question.prompt, style: textTheme.headlineSmall),
                          if (question.sentenceWithBlank != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              width: double.infinity,
                              padding: AppSpacing.compactCardPadding,
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerLow,
                                borderRadius: AppRadius.cardMd,
                                border: Border.all(color: colors.outlineVariant),
                              ),
                              child: Text(
                                '“${question.sentenceWithBlank}”',
                                style: textTheme.titleMedium?.copyWith(
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          TextButton.icon(
                            onPressed: () => setState(() => _showHint = !_showHint),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(
                                AppSpacing.minTouchTarget,
                                AppSpacing.minTouchTarget,
                              ),
                            ),
                            icon: Icon(
                              _showHint
                                  ? Icons.lightbulb_rounded
                                  : Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: polarity.learning,
                            ),
                            label: Text(_showHint ? 'Hide Hint' : 'Show Hint'),
                          ),
                          if (_showHint)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(top: AppSpacing.xs),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: polarity.learningContainer,
                                borderRadius: AppRadius.cardSm,
                              ),
                              child: Text(
                                question.hint,
                                style: textTheme.bodySmall?.copyWith(
                                  color: polarity.onLearningContainer,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Options ───────────────────────────────────────────────
                  for (final option in question.options) ...[
                    _QuizOptionButton(
                      label: option,
                      answered: answered,
                      isSelected: _selectedAnswer == option,
                      isCorrect:
                          option.toLowerCase() == question.correctAnswer.toLowerCase(),
                      onTap: () => _selectOption(option),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                  // ── Instant Color-Coded Feedback ──────────────────────────
                  if (answered) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: AppSpacing.cardPadding,
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? polarity.masteredContainer
                            : polarity.antonymContainer,
                        borderRadius: AppRadius.cardLg,
                        border: Border.all(
                          color: isCorrect
                              ? polarity.mastered.withValues(alpha: 0.4)
                              : polarity.antonymAccent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.error_outline_rounded,
                                color: isCorrect
                                    ? polarity.mastered
                                    : polarity.antonymAccent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  isCorrect
                                      ? 'Correct!'
                                      : 'Not quite — the answer is “${question.correctAnswer}”',
                                  style: textTheme.titleMedium?.copyWith(
                                    color: isCorrect
                                        ? polarity.onMasteredContainer
                                        : polarity.onAntonymContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            question.explanation,
                            style: textTheme.bodyMedium?.copyWith(
                              color: isCorrect
                                  ? polarity.onMasteredContainer
                                  : polarity.onAntonymContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AntonymVisualizer(pair: question.pair, compact: true),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Footer Next Step Button ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: answered && !_saving ? _nextStep : null,
                  icon: Icon(
                    _currentIndex < _questions.length - 1
                        ? Icons.arrow_forward_rounded
                        : Icons.check_rounded,
                  ),
                  label: Text(
                    _currentIndex < _questions.length - 1
                        ? 'Next Step'
                        : 'Finish Session',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizOptionButton extends StatelessWidget {
  const _QuizOptionButton({
    required this.label,
    required this.answered,
    required this.isSelected,
    required this.isCorrect,
    required this.onTap,
  });

  final String label;
  final bool answered;
  final bool isSelected;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    var bg = colors.surface;
    var border = colors.outlineVariant;
    var fg = colors.onSurface;
    IconData? icon;

    if (answered) {
      if (isCorrect) {
        bg = polarity.masteredContainer;
        border = polarity.mastered;
        fg = polarity.onMasteredContainer;
        icon = Icons.check_circle_rounded;
      } else if (isSelected) {
        bg = polarity.antonymContainer;
        border = polarity.antonymAccent;
        fg = polarity.onAntonymContainer;
        icon = Icons.cancel_rounded;
      }
    }

    return Material(
      color: bg,
      borderRadius: AppRadius.cardMd,
      child: InkWell(
        onTap: answered ? null : onTap,
        borderRadius: AppRadius.cardMd,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget + 6),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardMd,
            border: Border.all(
              color: border,
              width: (answered && (isCorrect || isSelected)) ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.titleMedium?.copyWith(color: fg),
                ),
              ),
              if (icon != null) Icon(icon, color: fg, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickSessionSummary extends StatelessWidget {
  const _QuickSessionSummary({
    required this.session,
    required this.scopeLabel,
    required this.onDone,
  });

  final PracticeSession session;
  final String scopeLabel;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;
    final percent = (session.accuracy * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Session Complete')),
      body: Center(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    percent >= 80
                        ? Icons.emoji_events_rounded
                        : Icons.trending_up_rounded,
                    size: 56,
                    color: percent >= 80 ? polarity.mastered : polarity.wordAccent,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('$percent% Accuracy', style: textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'You scored ${session.score} out of ${session.total} in $scopeLabel.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onDone,
                      child: const Text('Back to Practice'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
