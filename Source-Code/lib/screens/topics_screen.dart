import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/topic_icons.dart';
import 'guide_screen.dart';

class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key, this.onTopicSelected});

  /// Optional callback invoked when a user taps a topic card.
  final ValueChanged<AntonymTopic>? onTopicSelected;

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final topics = controller.topics;
    final totalPairs = controller.allPairs.length;
    final totalMastered = controller.masteredCount;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Topics', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Organized antonym resources by everyday theme',
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.lg),

          // ── Overall Summary Strip ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.cardMd,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(Icons.library_books_outlined, size: 20, color: polarity.wordAccent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${topics.length} topics · $totalPairs pairs',
                    style: textTheme.labelLarge,
                  ),
                ),
                Text(
                  '$totalMastered mastered',
                  style: textTheme.labelMedium?.copyWith(color: polarity.mastered),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // ── Quick Link to Antonym Guide ───────────────────────────────────
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
                );
              },
              child: Container(
                padding: AppSpacing.compactCardPadding,
                decoration: BoxDecoration(
                  color: polarity.wordContainer.withValues(alpha: 0.55),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm + 2),
                      decoration: BoxDecoration(
                        color: polarity.wordAccent,
                        borderRadius: AppRadius.cardMd,
                      ),
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: polarity.onWordAccent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Antonym Guide',
                            style: textTheme.titleMedium?.copyWith(
                              color: polarity.onWordContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Gradable, complementary & relational opposites + prefix rules',
                            style: textTheme.bodySmall?.copyWith(
                              color: polarity.onWordContainer.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: polarity.wordAccent,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Organized Topic Cards ─────────────────────────────────────────
          for (final topic in topics) ...[
            _TopicCard(
              topic: topic,
              pairs: controller.pairsForTopic(topic.id),
              masteredCount: controller.topicMasteredCount(topic.id),
              completion: controller.topicCompletion(topic.id),
              onTap: () {
                if (onTopicSelected != null) {
                  onTopicSelected!(topic);
                } else {
                  _showTopicPreview(context, topic, controller.pairsForTopic(topic.id));
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }

  void _showTopicPreview(
    BuildContext context,
    AntonymTopic topic,
    List<AntonymPair> pairs,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(topic.name, style: textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(topic.description, style: textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final pair in pairs.take(6))
                    Container(
                      padding: AppSpacing.chipPadding,
                      decoration: BoxDecoration(
                        color: polarity.bridgeSurface,
                        borderRadius: AppRadius.full,
                      ),
                      child: Text(
                        '${pair.word} ↔ ${pair.antonym}',
                        style: textTheme.labelMedium?.copyWith(
                          color: polarity.onBridgeSurface,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.pairs,
    required this.masteredCount,
    required this.completion,
    required this.onTap,
  });

  final AntonymTopic topic;
  final List<AntonymPair> pairs;
  final int masteredCount;
  final double completion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final accent = topicAccentColor(context, topic.colorToken);
    final container = topicContainerColor(context, topic.colorToken);
    final mix = countByDifficulty(pairs);
    final percent = (completion * 100).round();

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: container,
                      borderRadius: AppRadius.cardMd,
                    ),
                    child: Icon(
                      topicIconData(topic.icon),
                      color: accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(topic.name, style: textTheme.titleMedium),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xxs + 1,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainer,
                                borderRadius: AppRadius.full,
                              ),
                              child: Text(
                                '${pairs.length} pairs',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          topic.description,
                          style: textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Difficulty mix pills
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if ((mix[DifficultyLevel.beginner] ?? 0) > 0)
                    _DifficultyPill(
                      label: '${mix[DifficultyLevel.beginner]} Easy',
                      dotColor: polarity.mastered,
                    ),
                  if ((mix[DifficultyLevel.intermediate] ?? 0) > 0)
                    _DifficultyPill(
                      label: '${mix[DifficultyLevel.intermediate]} Mid',
                      dotColor: polarity.wordAccent,
                    ),
                  if ((mix[DifficultyLevel.advanced] ?? 0) > 0)
                    _DifficultyPill(
                      label: '${mix[DifficultyLevel.advanced]} Adv',
                      dotColor: polarity.antonymAccent,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Live mastery progress bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$masteredCount of ${pairs.length} mastered',
                    style: textTheme.labelSmall,
                  ),
                  Text(
                    '$percent%',
                    style: textTheme.labelSmall?.copyWith(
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
                  minHeight: 7,
                  backgroundColor: colors.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    completion >= 1.0 ? polarity.mastered : accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyPill extends StatelessWidget {
  const _DifficultyPill({required this.label, required this.dotColor});

  final String label;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 1,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.full,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: textTheme.labelSmall),
        ],
      ),
    );
  }
}
