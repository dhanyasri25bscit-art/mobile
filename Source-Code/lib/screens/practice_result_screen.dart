import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/antonym_visualizer.dart';
import 'flashcard_screen.dart';
import 'match_game_screen.dart';
import 'pair_detail_screen.dart';
import 'quiz_screen.dart';

class PracticeResultScreen extends StatefulWidget {
  const PracticeResultScreen({
    super.key,
    required this.session,
    required this.scopeLabel,
    this.newlyMasteredPairIds = const [],
  });

  final PracticeSession session;
  final String scopeLabel;
  final List<String> newlyMasteredPairIds;

  @override
  State<PracticeResultScreen> createState() => _PracticeResultScreenState();
}

class _PracticeResultScreenState extends State<PracticeResultScreen> {
  bool _savedMissed = false;

  Future<void> _saveMissedToReference(
    AntoraController controller,
    List<AntonymPair> missedPairs,
  ) async {
    var added = 0;
    for (final pair in missedPairs) {
      if (!controller.progressFor(pair.id).isBookmarked) {
        await controller.toggleBookmark(pair.id);
        added += 1;
      }
    }
    if (!mounted) return;
    setState(() => _savedMissed = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added == 0
              ? 'All missed pairs are already saved in your Reference.'
              : 'Saved $added missed pair${added == 1 ? '' : 's'} to your Reference.',
        ),
      ),
    );
  }

  void _retryMissed(List<AntonymPair> missedPairs) {
    if (missedPairs.isEmpty) return;

    final route = switch (widget.session.mode) {
      PracticeMode.contextQuiz => MaterialPageRoute<void>(
          builder: (_) => QuizScreen(
            pairs: missedPairs,
            scopeLabel: 'Retry Missed',
            topicId: widget.session.topicId,
          ),
        ),
      PracticeMode.matchOpposites => MaterialPageRoute<void>(
          builder: (_) => MatchGameScreen(
            pairs: missedPairs,
            scopeLabel: 'Retry Missed',
            topicId: widget.session.topicId,
          ),
        ),
      PracticeMode.flashcards => MaterialPageRoute<void>(
          builder: (_) => FlashcardScreen(
            pairs: missedPairs,
            scopeLabel: 'Retry Missed',
            topicId: widget.session.topicId,
          ),
        ),
    };

    Navigator.of(context).pushReplacement(route);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final session = widget.session;
    final percent = (session.accuracy * 100).round();
    final streakDays = controller.streakDays;

    final missedPairs = session.missedPairIds
        .map(controller.pairById)
        .whereType<AntonymPair>()
        .toList(growable: false);

    final newlyMastered = widget.newlyMasteredPairIds
        .map(controller.pairById)
        .whereType<AntonymPair>()
        .toList(growable: false);

    final highlightColor = percent >= 80
        ? polarity.mastered
        : percent >= 50
            ? polarity.wordAccent
            : polarity.antonymAccent;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Results')),
      body: ListView(
        padding: AppSpacing.responsivePadding(context),
        children: [
          // ── Hero Score & Accuracy Summary ─────────────────────────────────
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                children: [
                  Semantics(
                    label:
                        '$percent percent accuracy, ${session.score} out of ${session.total} correct',
                    container: true,
                    child: SizedBox(
                      width: 108,
                      height: 108,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 108,
                            height: 108,
                            child: CircularProgressIndicator(
                              value: session.accuracy.clamp(0.0, 1.0),
                              strokeWidth: 10,
                              strokeCap: StrokeCap.round,
                              backgroundColor: colors.surfaceContainerHighest,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(highlightColor),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$percent%',
                                style: textTheme.headlineMedium?.copyWith(
                                  color: highlightColor,
                                ),
                              ),
                              Text('Accuracy', style: textTheme.labelSmall),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    percent >= 80
                        ? 'Strong session!'
                        : percent >= 50
                            ? 'Solid progress!'
                            : 'Good warmup — keep going!',
                    style: textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${session.mode.label} · ${widget.scopeLabel}',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _ResultStatTile(
                          label: 'Score',
                          value: '${session.score}/${session.total}',
                          color: highlightColor,
                          background: colors.surfaceContainerLow,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _ResultStatTile(
                          label: 'Streak',
                          value: '$streakDays day${streakDays == 1 ? '' : 's'}',
                          color: polarity.learning,
                          background: polarity.learningContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _ResultStatTile(
                          label: 'Missed',
                          value: '${missedPairs.length}',
                          color: missedPairs.isEmpty
                              ? polarity.mastered
                              : polarity.antonymAccent,
                          background: missedPairs.isEmpty
                              ? polarity.masteredContainer
                              : polarity.antonymContainer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ── Newly Mastered Pairs ──────────────────────────────────────────
          if (newlyMastered.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: AppSpacing.compactCardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 20,
                          color: polarity.mastered,
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Text(
                          'Newly Mastered (${newlyMastered.length})',
                          style: textTheme.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final pair in newlyMastered)
                          ActionChip(
                            backgroundColor: polarity.masteredContainer,
                            label: Text(
                              '${pair.word} ↔ ${pair.antonym}',
                              style: textTheme.labelMedium?.copyWith(
                                color: polarity.onMasteredContainer,
                              ),
                            ),
                            onPressed: () => PairDetailScreen.show(context, pair),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],

          // ── Expandable Review Missed Pairs List ───────────────────────────
          if (missedPairs.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Review Missed Pairs (${missedPairs.length})',
                  style: textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final pair in missedPairs) ...[
              Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  title: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        _capitalize(pair.word),
                        style: textTheme.titleMedium?.copyWith(
                          color: polarity.wordAccent,
                        ),
                      ),
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 16,
                        color: colors.onSurfaceVariant,
                      ),
                      Text(
                        _capitalize(pair.antonym),
                        style: textTheme.titleMedium?.copyWith(
                          color: polarity.antonymAccent,
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    pair.simpleExplanation,
                    style: textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  children: [
                    AntonymVisualizer(pair: pair, compact: true),
                    const SizedBox(height: AppSpacing.md),
                    Text(pair.simpleExplanation, style: textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text('• “${pair.wordExample}”', style: textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Text('• “${pair.antonymExample}”', style: textTheme.bodySmall),
                    const SizedBox(height: AppSpacing.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => PairDetailScreen.show(context, pair),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: const Text('Open 3-step breakdown'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],

          const SizedBox(height: AppSpacing.xl),

          // ── Quick Actions ─────────────────────────────────────────────────
          if (missedPairs.isNotEmpty) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _retryMissed(missedPairs),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Retry Missed'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _saveMissedToReference(controller, missedPairs),
                icon: Icon(
                  _savedMissed ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined,
                ),
                label: Text(
                  _savedMissed
                      ? 'Saved to Reference'
                      : 'Save Missed to Reference',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          SizedBox(
            width: double.infinity,
            child: missedPairs.isEmpty
                ? FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to Practice'),
                  )
                : TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Back to Practice'),
                  ),
          ),
        ],
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}

class _ResultStatTile extends StatelessWidget {
  const _ResultStatTile({
    required this.label,
    required this.value,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.cardMd,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(label, style: textTheme.labelSmall),
        ],
      ),
    );
  }
}
