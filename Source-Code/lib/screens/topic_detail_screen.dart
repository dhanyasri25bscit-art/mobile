import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/topic_icons.dart';
import '../widgets/antonym_visualizer.dart';
import '../widgets/export_reference_sheet.dart';
import 'custom_pair_form_screen.dart';
import 'pair_detail_screen.dart';

enum _TopicFilter {
  all('All'),
  newPairs('New'),
  learning('Learning'),
  mastered('Mastered'),
  bookmarked('Bookmarked');

  const _TopicFilter(this.label);

  final String label;
}

class TopicDetailScreen extends StatefulWidget {
  const TopicDetailScreen({
    super.key,
    required this.topic,
    this.onPracticeTopic,
    this.onPairSelected,
  });

  final AntonymTopic topic;
  final ValueChanged<String>? onPracticeTopic;
  final ValueChanged<AntonymPair>? onPairSelected;

  @override
  State<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends State<TopicDetailScreen> {
  _TopicFilter _filter = _TopicFilter.all;
  bool _cardView = false;

  List<AntonymPair> _applyFilter(
    AntoraController controller,
    List<AntonymPair> pairs,
  ) {
    return pairs.where((pair) {
      final progress = controller.progressFor(pair.id);
      return switch (_filter) {
        _TopicFilter.all => true,
        _TopicFilter.newPairs => progress.masteryLevel == MasteryLevel.newPair,
        _TopicFilter.learning => progress.masteryLevel == MasteryLevel.learning,
        _TopicFilter.mastered => progress.masteryLevel == MasteryLevel.mastered,
        _TopicFilter.bookmarked => progress.isBookmarked,
      };
    }).toList(growable: false);
  }

  void _handlePractice() {
    if (widget.onPracticeTopic != null) {
      Navigator.of(context).pop();
      widget.onPracticeTopic!(widget.topic.id);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ready to practice ${widget.topic.name}.'),
        ),
      );
    }
  }

  void _showPairSheet(AntoraController controller, AntonymPair pair) {
    if (widget.onPairSelected != null) {
      widget.onPairSelected!(pair);
      return;
    }
    PairDetailScreen.show(context, pair);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final topicPairs = controller.pairsForTopic(widget.topic.id);
    final filtered = _applyFilter(controller, topicPairs);
    final mastered = controller.topicMasteredCount(widget.topic.id);
    final completion = controller.topicCompletion(widget.topic.id);
    final accent = topicAccentColor(context, widget.topic.colorToken);
    final container = topicContainerColor(context, widget.topic.colorToken);

    var learningCount = 0;
    var newCount = 0;
    var bookmarkedCount = 0;
    for (final pair in topicPairs) {
      final p = controller.progressFor(pair.id);
      if (p.masteryLevel == MasteryLevel.learning) learningCount++;
      if (p.masteryLevel == MasteryLevel.newPair) newCount++;
      if (p.isBookmarked) bookmarkedCount++;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.topic.name),
        actions: [
          if (filtered.isNotEmpty)
            IconButton(
              onPressed: () => ExportReferenceSheet.show(
                context,
                title: widget.topic.name,
                pairs: filtered,
              ),
              tooltip: 'Export topic list',
              icon: const Icon(Icons.ios_share_rounded),
            ),
          IconButton(
            onPressed: () => CustomPairFormScreen.show(
              context,
              initialTopicId: widget.topic.id,
            ),
            tooltip: 'Add custom pair to this topic',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: [
                // ── Topic Mastery Header ────────────────────────────────────
                Card(
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: container,
                                borderRadius: AppRadius.cardMd,
                              ),
                              child: Icon(
                                topicIconData(widget.topic.icon),
                                color: accent,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${topicPairs.length} antonym pairs',
                                    style: textTheme.labelMedium?.copyWith(color: accent),
                                  ),
                                  Text(
                                    widget.topic.description,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$mastered of ${topicPairs.length} mastered',
                              style: textTheme.labelLarge,
                            ),
                            Text(
                              '${(completion * 100).round()}%',
                              style: textTheme.labelLarge?.copyWith(
                                color: completion >= 1.0 ? polarity.mastered : accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ClipRRect(
                          borderRadius: AppRadius.full,
                          child: LinearProgressIndicator(
                            value: completion.clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: colors.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              completion >= 1.0 ? polarity.mastered : accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.xs,
                          children: [
                            _MiniCount(label: 'New', count: newCount, color: colors.outline),
                            _MiniCount(
                              label: 'Learning',
                              count: learningCount,
                              color: polarity.learning,
                            ),
                            _MiniCount(
                              label: 'Mastered',
                              count: mastered,
                              color: polarity.mastered,
                            ),
                            _MiniCount(
                              label: 'Saved',
                              count: bookmarkedCount,
                              color: polarity.antonymAccent,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // ── Filter Chips ────────────────────────────────────────────
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _TopicFilter.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final option = _TopicFilter.values[index];
                      return FilterChip(
                        label: Text(option.label),
                        selected: _filter == option,
                        onSelected: (_) => setState(() => _filter = option),
                      );
                    },
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // ── View Mode Toggle Header ─────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${filtered.length} step${filtered.length == 1 ? '' : 's'} shown',
                        style: textTheme.titleSmall,
                      ),
                    ),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment<bool>(
                          value: false,
                          icon: Icon(Icons.view_list_rounded, size: 18),
                          tooltip: 'List view',
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          icon: Icon(Icons.view_agenda_outlined, size: 18),
                          tooltip: 'Card view',
                        ),
                      ],
                      selected: {_cardView},
                      onSelectionChanged: (selection) {
                        setState(() => _cardView = selection.first);
                      },
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                // ── Pair List / Cards or Empty State ────────────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: filtered.isEmpty
                      ? Card(
                          key: const ValueKey('empty'),
                          child: Padding(
                            padding: AppSpacing.cardPadding,
                            child: Column(
                              children: [
                                Icon(
                                  Icons.filter_list_off_rounded,
                                  size: 36,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'No pairs match "${_filter.label}"',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Try another filter or show all pairs in this topic.',
                                  style: textTheme.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _filter = _TopicFilter.all),
                                  child: const Text('Show all pairs'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          key: ValueKey('${_filter.name}_$_cardView'),
                          children: [
                            for (var i = 0; i < filtered.length; i++) ...[
                              if (_cardView)
                                _PairCardItem(
                                  stepNumber: i + 1,
                                  pair: filtered[i],
                                  progress: controller.progressFor(filtered[i].id),
                                  onTap: () =>
                                      _showPairSheet(controller, filtered[i]),
                                  onToggleBookmark: () =>
                                      controller.toggleBookmark(filtered[i].id),
                                )
                              else
                                _PairListItem(
                                  stepNumber: i + 1,
                                  pair: filtered[i],
                                  progress: controller.progressFor(filtered[i].id),
                                  onTap: () =>
                                      _showPairSheet(controller, filtered[i]),
                                  onToggleBookmark: () =>
                                      controller.toggleBookmark(filtered[i].id),
                                ),
                              const SizedBox(height: AppSpacing.sm + 2),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),

          // ── Sticky "Practice This Topic" Button ───────────────────────────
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
                  onPressed: _handlePractice,
                  style: FilledButton.styleFrom(backgroundColor: accent),
                  icon: const Icon(Icons.quiz_outlined),
                  label: const Text('Practice This Topic'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PairListItem extends StatelessWidget {
  const _PairListItem({
    required this.stepNumber,
    required this.pair,
    required this.progress,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final int stepNumber;
  final AntonymPair pair;
  final UserPairProgress progress;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceContainer,
                  borderRadius: AppRadius.cardSm,
                ),
                child: Text(
                  '$stepNumber',
                  style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        Text(
                          _capitalize(pair.word),
                          style: textTheme.titleMedium?.copyWith(color: polarity.wordAccent),
                        ),
                        Icon(
                          Icons.swap_horiz_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        Text(
                          _capitalize(pair.antonym),
                          style: textTheme.titleMedium?.copyWith(color: polarity.antonymAccent),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      pair.simpleExplanation,
                      style: textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    Wrap(
                      spacing: AppSpacing.xs + 2,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _MasteryBadge(level: progress.masteryLevel),
                        Text(
                          pair.partOfSpeech.label,
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleBookmark,
                tooltip: progress.isBookmarked ? 'Remove bookmark' : 'Save pair',
                icon: Icon(
                  progress.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: progress.isBookmarked
                      ? polarity.antonymAccent
                      : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PairCardItem extends StatelessWidget {
  const _PairCardItem({
    required this.stepNumber,
    required this.pair,
    required this.progress,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final int stepNumber;
  final AntonymPair pair;
  final UserPairProgress progress;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.compactCardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('STEP $stepNumber', style: textTheme.labelSmall),
                  const SizedBox(width: AppSpacing.sm),
                  _MasteryBadge(level: progress.masteryLevel),
                  const Spacer(),
                  IconButton(
                    onPressed: onToggleBookmark,
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTouchTarget,
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    tooltip: progress.isBookmarked ? 'Remove bookmark' : 'Save pair',
                    icon: Icon(
                      progress.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: progress.isBookmarked
                          ? polarity.antonymAccent
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AntonymVisualizer(
                pair: pair,
                compact: true,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(pair.simpleExplanation, style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _MasteryBadge extends StatelessWidget {
  const _MasteryBadge({required this.level});

  final MasteryLevel level;

  @override
  Widget build(BuildContext context) {
    final polarity = context.polarity;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (bg, fg) = switch (level) {
      MasteryLevel.newPair => (colors.surfaceContainer, colors.onSurfaceVariant),
      MasteryLevel.learning => (polarity.learningContainer, polarity.onLearningContainer),
      MasteryLevel.mastered => (polarity.masteredContainer, polarity.onMasteredContainer),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.full,
      ),
      child: Text(
        level.label,
        style: textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}

class _MiniCount extends StatelessWidget {
  const _MiniCount({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text('$count $label', style: textTheme.labelSmall),
      ],
    );
  }
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}
