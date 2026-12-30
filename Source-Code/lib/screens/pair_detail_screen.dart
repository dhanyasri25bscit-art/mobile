import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/antonym_visualizer.dart';
import '../widgets/export_reference_sheet.dart';
import 'custom_pair_form_screen.dart';

/// Guided 3-step interactive detail view for learning, visualizing, checking,
/// bookmarking, and annotating an [AntonymPair].
class PairDetailScreen extends StatefulWidget {
  const PairDetailScreen({super.key, required this.pair});

  final AntonymPair pair;

  static Future<void> show(BuildContext context, AntonymPair pair) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PairDetailScreen(pair: pair)),
    );
  }

  @override
  State<PairDetailScreen> createState() => _PairDetailScreenState();
}

class _PairDetailScreenState extends State<PairDetailScreen> {
  static const List<String> _stepLabels = [
    'Understand',
    'Context',
    'Quick Check',
  ];

  int _currentStep = 0;
  String? _selectedAnswer;
  bool _noteInitialized = false;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_noteInitialized) {
      final controller = AntoraScope.of(context);
      _noteController.text = controller.progressFor(widget.pair.id).personalNote;
      _noteInitialized = true;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<String> _buildQuickCheckOptions(AntoraController controller) {
    final target = widget.pair.antonym;
    final pool = <String>{};

    // Prefer same-topic distractors first, then fall back to all pairs.
    for (final candidate in controller.pairsForTopic(widget.pair.topicId)) {
      if (candidate.id == widget.pair.id) continue;
      if (candidate.antonym.toLowerCase() != target.toLowerCase() &&
          candidate.antonym.toLowerCase() != widget.pair.word.toLowerCase()) {
        pool.add(candidate.antonym);
      }
      if (pool.length >= 2) break;
    }
    if (pool.length < 2) {
      for (final candidate in controller.allPairs) {
        if (candidate.id == widget.pair.id) continue;
        if (candidate.antonym.toLowerCase() != target.toLowerCase() &&
            candidate.antonym.toLowerCase() != widget.pair.word.toLowerCase()) {
          pool.add(candidate.antonym);
        }
        if (pool.length >= 2) break;
      }
    }

    final options = [target, ...pool.take(2)];
    options.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return options;
  }

  Future<void> _submitQuickCheck(
    AntoraController controller,
    String chosen,
  ) async {
    if (_selectedAnswer != null) return;
    final isCorrect = chosen.toLowerCase() == widget.pair.antonym.toLowerCase();
    setState(() => _selectedAnswer = chosen);
    await controller.recordPairAttempt(widget.pair.id, isCorrect: isCorrect);
  }

  Future<void> _saveNote(AntoraController controller) async {
    await controller.savePersonalNote(widget.pair.id, _noteController.text);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Personal note saved to your reference.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;
    final pair = controller.pairById(widget.pair.id) ?? widget.pair;
    final progress = controller.progressFor(pair.id);
    final topic = controller.topicById(pair.topicId);

    return Scaffold(
      appBar: AppBar(
        title: Text(topic?.name ?? 'Pair Details'),
        actions: [
          IconButton(
            onPressed: () => ExportReferenceSheet.show(
              context,
              title: '${pair.word} ↔ ${pair.antonym}',
              pairs: [pair],
              isSinglePair: true,
            ),
            tooltip: 'Copy pair',
            icon: const Icon(Icons.copy_rounded),
          ),
          if (pair.isCustom)
            IconButton(
              onPressed: () async {
                await CustomPairFormScreen.show(context, existingPair: pair);
                if (!context.mounted) return;
                if (controller.pairById(pair.id) == null) {
                  Navigator.of(context).pop();
                }
              },
              tooltip: 'Edit custom pair',
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            onPressed: () => controller.toggleBookmark(pair.id),
            tooltip:
                progress.isBookmarked ? 'Remove bookmark' : 'Save to reference',
            icon: Icon(
              progress.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: progress.isBookmarked
                  ? polarity.antonymAccent
                  : colors.onSurface,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Interactive 3-Step Header Bar ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                for (var i = 0; i < _stepLabels.length; i++) ...[
                  Expanded(
                    child: _StepTab(
                      number: i + 1,
                      label: _stepLabels[i],
                      isActive: _currentStep == i,
                      isCompleted: _currentStep > i,
                      onTap: () => setState(() => _currentStep = i),
                    ),
                  ),
                  if (i < _stepLabels.length - 1)
                    const SizedBox(width: AppSpacing.xs + 2),
                ],
              ],
            ),
          ),

          // ── Main Scrollable Content ───────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xs,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: switch (_currentStep) {
                    0 => _StepUnderstand(key: const ValueKey(0), pair: pair),
                    1 => _StepContext(key: const ValueKey(1), pair: pair),
                    _ => _StepQuickCheck(
                        key: const ValueKey(2),
                        pair: pair,
                        options: _buildQuickCheckOptions(controller),
                        selectedAnswer: _selectedAnswer,
                        onSelect: (option) => _submitQuickCheck(controller, option),
                        onRetry: () => setState(() => _selectedAnswer = null),
                      ),
                  },
                ),

                const SizedBox(height: AppSpacing.xxl),

                // ── Mastery Selector Card ───────────────────────────────────
                Card(
                  child: Padding(
                    padding: AppSpacing.compactCardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mastery Level', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<MasteryLevel>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: MasteryLevel.newPair,
                                label: Text('New'),
                              ),
                              ButtonSegment(
                                value: MasteryLevel.learning,
                                label: Text('Learning'),
                              ),
                              ButtonSegment(
                                value: MasteryLevel.mastered,
                                label: Text('Mastered'),
                              ),
                            ],
                            selected: {progress.masteryLevel},
                            onSelectionChanged: (selection) {
                              controller.setMasteryLevel(pair.id, selection.first);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // ── Editable Personal Note Card ─────────────────────────────
                Card(
                  child: Padding(
                    padding: AppSpacing.compactCardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              size: 20,
                              color: polarity.wordAccent,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text('Personal Note', style: textTheme.titleMedium),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Add a memory cue or your own everyday sentence.',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          controller: _noteController,
                          maxLines: 3,
                          minLines: 2,
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            hintText: 'e.g., Remember this phrase for emails…',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonalIcon(
                            onPressed: () => _saveNote(controller),
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label: const Text('Save note'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Step Navigation Footer ────────────────────────────────────────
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
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _currentStep -= 1),
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Back'),
                      ),
                    )
                  else
                    const Spacer(),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        if (_currentStep < _stepLabels.length - 1) {
                          setState(() => _currentStep += 1);
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: Icon(
                        _currentStep < _stepLabels.length - 1
                            ? Icons.arrow_forward_rounded
                            : Icons.check_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _currentStep < _stepLabels.length - 1
                            ? 'Next Step'
                            : 'Done',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTab extends StatelessWidget {
  const _StepTab({
    required this.number,
    required this.label,
    required this.isActive,
    required this.isCompleted,
    required this.onTap,
  });

  final int number;
  final String label;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final polarity = context.polarity;
    final textTheme = Theme.of(context).textTheme;

    final bg = isActive
        ? polarity.wordContainer
        : isCompleted
            ? polarity.masteredContainer
            : colors.surfaceContainerLow;
    final fg = isActive
        ? polarity.wordAccent
        : isCompleted
            ? polarity.mastered
            : colors.onSurfaceVariant;
    final border = isActive
        ? polarity.wordBorder
        : isCompleted
            ? polarity.mastered.withValues(alpha: 0.35)
            : colors.outlineVariant;

    return Semantics(
      button: true,
      selected: isActive,
      label: 'Step $number: $label',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardMd,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs + 2,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: AppRadius.cardMd,
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isCompleted ? Icons.check_circle_rounded : Icons.circle,
                size: isCompleted ? 14 : 8,
                color: fg,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  '$number. $label',
                  style: textTheme.labelSmall?.copyWith(color: fg),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepUnderstand extends StatelessWidget {
  const _StepUnderstand({super.key, required this.pair});

  final AntonymPair pair;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STEP 1 · VISUALIZE & UNDERSTAND',
                  style: textTheme.labelSmall?.copyWith(color: polarity.wordAccent),
                ),
                const SizedBox(height: AppSpacing.md),
                AntonymVisualizer(pair: pair),
                const SizedBox(height: AppSpacing.lg),
                Text('Simple Explanation', style: textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(pair.simpleExplanation, style: textTheme.bodyLarge),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepContext extends StatelessWidget {
  const _StepContext({super.key, required this.pair});

  final AntonymPair pair;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STEP 2 · EVERYDAY SITUATIONS',
              style: textTheme.labelSmall?.copyWith(color: polarity.wordAccent),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Compare how both words sound in natural conversation.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            _ContextSentenceCard(
              tag: 'USE "${pair.word.toUpperCase()}"',
              sentence: pair.wordExample,
              accent: polarity.wordAccent,
              background: polarity.wordContainer,
              foreground: polarity.onWordContainer,
              border: polarity.wordBorder,
            ),
            const SizedBox(height: AppSpacing.md),
            _ContextSentenceCard(
              tag: 'USE "${pair.antonym.toUpperCase()}"',
              sentence: pair.antonymExample,
              accent: polarity.antonymAccent,
              background: polarity.antonymContainer,
              foreground: polarity.onAntonymContainer,
              border: polarity.antonymBorder,
            ),
          ],
        ),
      ),
    );
  }
}

class _ContextSentenceCard extends StatelessWidget {
  const _ContextSentenceCard({
    required this.tag,
    required this.sentence,
    required this.accent,
    required this.background,
    required this.foreground,
    required this.border,
  });

  final String tag;
  final String sentence;
  final Color accent;
  final Color background;
  final Color foreground;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: AppSpacing.compactCardPadding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.cardMd,
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tag, style: textTheme.labelSmall?.copyWith(color: accent)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '“$sentence”',
            style: textTheme.bodyLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepQuickCheck extends StatelessWidget {
  const _StepQuickCheck({
    super.key,
    required this.pair,
    required this.options,
    required this.selectedAnswer,
    required this.onSelect,
    required this.onRetry,
  });

  final AntonymPair pair;
  final List<String> options;
  final String? selectedAnswer;
  final ValueChanged<String> onSelect;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final polarity = context.polarity;

    final answered = selectedAnswer != null;
    final isCorrect = answered &&
        selectedAnswer!.toLowerCase() == pair.antonym.toLowerCase();

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STEP 3 · QUICK CHECK',
              style: textTheme.labelSmall?.copyWith(color: polarity.wordAccent),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Which word is the opposite of “${pair.word}”?',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tap one choice to test your recall.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            for (final option in options) ...[
              _QuickCheckOptionTile(
                label: option,
                answered: answered,
                isSelected: selectedAnswer == option,
                isCorrectOption:
                    option.toLowerCase() == pair.antonym.toLowerCase(),
                onTap: () => onSelect(option),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (answered) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: AppSpacing.compactCardPadding,
                decoration: BoxDecoration(
                  color: isCorrect
                      ? polarity.masteredContainer
                      : polarity.antonymContainer,
                  borderRadius: AppRadius.cardMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isCorrect
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          size: 18,
                          color: isCorrect
                              ? polarity.mastered
                              : polarity.antonymAccent,
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Expanded(
                          child: Text(
                            isCorrect
                                ? 'Nice work! Progress updated.'
                                : 'Close! The opposite is “${pair.antonym}”.',
                            style: textTheme.labelLarge?.copyWith(
                              color: isCorrect
                                  ? polarity.onMasteredContainer
                                  : polarity.onAntonymContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      pair.simpleExplanation,
                      style: textTheme.bodySmall?.copyWith(
                        color: isCorrect
                            ? polarity.onMasteredContainer
                            : polarity.onAntonymContainer,
                      ),
                    ),
                    if (!isCorrect) ...[
                      const SizedBox(height: AppSpacing.xs),
                      TextButton(
                        onPressed: onRetry,
                        style: TextButton.styleFrom(
                          foregroundColor: colors.onSurface,
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(
                            AppSpacing.minTouchTarget,
                            AppSpacing.minTouchTarget,
                          ),
                        ),
                        child: const Text('Try again'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickCheckOptionTile extends StatelessWidget {
  const _QuickCheckOptionTile({
    required this.label,
    required this.answered,
    required this.isSelected,
    required this.isCorrectOption,
    required this.onTap,
  });

  final String label;
  final bool answered;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final polarity = context.polarity;
    final textTheme = Theme.of(context).textTheme;

    var bg = colors.surfaceContainerLow;
    var border = colors.outlineVariant;
    var fg = colors.onSurface;
    IconData? trailing;

    if (answered) {
      if (isCorrectOption) {
        bg = polarity.masteredContainer;
        border = polarity.mastered;
        fg = polarity.onMasteredContainer;
        trailing = Icons.check_circle_rounded;
      } else if (isSelected) {
        bg = polarity.antonymContainer;
        border = polarity.antonymAccent;
        fg = polarity.onAntonymContainer;
        trailing = Icons.cancel_rounded;
      }
    }

    return Material(
      color: bg,
      borderRadius: AppRadius.cardMd,
      child: InkWell(
        onTap: answered ? null : onTap,
        borderRadius: AppRadius.cardMd,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardMd,
            border: Border.all(color: border, width: isSelected ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.titleMedium?.copyWith(color: fg),
                ),
              ),
              if (trailing != null) Icon(trailing, color: fg, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
