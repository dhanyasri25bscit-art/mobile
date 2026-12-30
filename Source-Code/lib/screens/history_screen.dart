import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/topic_icons.dart';
import 'pair_detail_screen.dart';

/// Shows overall learning progress, a 7-day activity streak visualization,
/// per-topic mastery bars, and expandable chronological practice history.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, this.referenceDate});

  /// Optional date override for deterministic 7-day chart tests.
  final DateTime? referenceDate;

  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const HistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final now = referenceDate ?? DateTime.now();
    final history = controller.practiceHistory;
    final totalMastered = controller.masteredCount;
    final totalPairs = controller.allPairs.length;
    final avgAccuracy = history.isEmpty
        ? 0
        : ((history.fold<double>(0, (sum, s) => sum + s.accuracy) /
                    history.length) *
                100)
            .round();

    return Scaffold(
      appBar: AppBar(title: const Text('Progress & History')),
      body: ListView(
        padding: AppSpacing.responsivePadding(context),
        children: [
          // ── Overview Metrics ──────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Mastered',
                  value: '$totalMastered/$totalPairs',
                  accent: polarity.mastered,
                  container: polarity.masteredContainer,
                  icon: Icons.verified_outlined,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _MetricCard(
                  label: 'Avg Score',
                  value: history.isEmpty ? '—' : '$avgAccuracy%',
                  accent: polarity.wordAccent,
                  container: polarity.wordContainer,
                  icon: Icons.insights_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Streak',
                  value: '${controller.streakDays}d',
                  accent: polarity.learning,
                  container: polarity.learningContainer,
                  icon: Icons.local_fire_department_rounded,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _MetricCard(
                  label: 'Best Streak',
                  value: '${controller.longestStreak}d',
                  accent: polarity.antonymAccent,
                  container: polarity.antonymContainer,
                  icon: Icons.emoji_events_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── 7-Day Activity Streak Visualization ───────────────────────────
          Text('Last 7 Days', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          _SevenDayActivityCard(
            now: now,
            activeDates: controller.streak.recentActiveDates.toSet(),
            history: history,
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Per-Topic Mastery Bars ────────────────────────────────────────
          Text('Mastery by Topic', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: AppSpacing.compactCardPadding,
              child: Column(
                children: [
                  for (var i = 0; i < controller.topics.length; i++) ...[
                    _TopicMasteryRow(
                      topic: controller.topics[i],
                      mastered: controller.topicMasteredCount(controller.topics[i].id),
                      total: controller.pairsForTopic(controller.topics[i].id).length,
                      completion: controller.topicCompletion(controller.topics[i].id),
                    ),
                    if (i < controller.topics.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Chronological Practice History ────────────────────────────────
          Text(
            'Practice Sessions (${history.length})',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (history.isEmpty)
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 40,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text('No practice sessions yet', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Finish a quiz, match game, or flashcard session to see your score history and missed pairs here.',
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            for (final session in history) ...[
              _SessionHistoryTile(session: session),
              const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.accent,
    required this.container,
    required this.icon,
  });

  final String label;
  final String value;
  final Color accent;
  final Color container;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: container,
                borderRadius: AppRadius.cardSm,
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    label,
                    style: textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SevenDayActivityCard extends StatelessWidget {
  const _SevenDayActivityCard({
    required this.now,
    required this.activeDates,
    required this.history,
  });

  final DateTime now;
  final Set<String> activeDates;
  final List<PracticeSession> history;

  static const List<String> _weekdays = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final today = DateTime(now.year, now.month, now.day);
    final days = List<DateTime>.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );

    final countsByDay = <String, int>{};
    for (final session in history) {
      final key = StreakData.dateKey(session.completedAt.toLocal());
      countsByDay[key] = (countsByDay[key] ?? 0) + session.total;
    }

    var maxCount = 1;
    for (final day in days) {
      final c = countsByDay[StreakData.dateKey(day)] ?? 0;
      if (c > maxCount) maxCount = c;
    }

    final activeCount = days.where((day) {
      final key = StreakData.dateKey(day);
      return activeDates.contains(key) || (countsByDay[key] ?? 0) > 0;
    }).length;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$activeCount of 7 days active',
                  style: textTheme.titleMedium,
                ),
                Text('Pairs practiced', style: textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 118,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < days.length; i++) ...[
                    Expanded(
                      child: _DayBar(
                        label: _weekdays[days[i].weekday - 1],
                        count: countsByDay[StreakData.dateKey(days[i])] ?? 0,
                        isActive: activeDates.contains(StreakData.dateKey(days[i])) ||
                            (countsByDay[StreakData.dateKey(days[i])] ?? 0) > 0,
                        isToday: i == days.length - 1,
                        maxCount: maxCount,
                        barColor: i == days.length - 1
                            ? polarity.wordAccent
                            : polarity.mastered,
                        emptyColor: colors.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayBar extends StatelessWidget {
  const _DayBar({
    required this.label,
    required this.count,
    required this.isActive,
    required this.isToday,
    required this.maxCount,
    required this.barColor,
    required this.emptyColor,
  });

  final String label;
  final int count;
  final bool isActive;
  final bool isToday;
  final int maxCount;
  final Color barColor;
  final Color emptyColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final heightFactor = count > 0
        ? (count / maxCount).clamp(0.18, 1.0)
        : (isActive ? 0.2 : 0.08);
    final barHeight = 68.0 * heightFactor;

    return Semantics(
      label: '$label: $count pairs practiced${isToday ? ', today' : ''}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            count > 0 ? '$count' : '',
            style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            width: 22,
            height: barHeight,
            decoration: BoxDecoration(
              color: isActive ? barColor : emptyColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
                bottom: Radius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? barColor.withValues(alpha: 0.16) : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: isToday ? barColor : colors.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicMasteryRow extends StatelessWidget {
  const _TopicMasteryRow({
    required this.topic,
    required this.mastered,
    required this.total,
    required this.completion,
  });

  final AntonymTopic topic;
  final int mastered;
  final int total;
  final double completion;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final accent = topicAccentColor(context, topic.colorToken);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(topicIconData(topic.icon), size: 18, color: accent),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                topic.name,
                style: textTheme.labelLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '$mastered/$total · ${(completion * 100).round()}%',
              style: textTheme.labelSmall,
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
            valueColor: AlwaysStoppedAnimation<Color>(accent),
          ),
        ),
      ],
    );
  }
}

class _SessionHistoryTile extends StatelessWidget {
  const _SessionHistoryTile({required this.session});

  final PracticeSession session;

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final topicLabel = session.topicId == null
        ? 'Mixed scope'
        : (controller.topicById(session.topicId!)?.name ?? session.topicId!);
    final missedPairs = session.missedPairIds
        .map(controller.pairById)
        .whereType<AntonymPair>()
        .toList(growable: false);
    final isStrong = session.accuracy >= 0.8;

    return Card(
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
        title: Row(
          children: [
            Expanded(
              child: Text(session.mode.label, style: textTheme.titleMedium),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: isStrong
                    ? polarity.masteredContainer
                    : polarity.learningContainer,
                borderRadius: AppRadius.full,
              ),
              child: Text(
                '${session.score}/${session.total} (${(session.accuracy * 100).round()}%)',
                style: textTheme.labelSmall?.copyWith(
                  color: isStrong
                      ? polarity.onMasteredContainer
                      : polarity.onLearningContainer,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          '$topicLabel · ${_formatDate(session.completedAt)}',
          style: textTheme.bodySmall,
        ),
        children: [
          if (missedPairs.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Perfect round — no missed pairs!',
                style: textTheme.bodySmall?.copyWith(color: polarity.mastered),
              ),
            )
          else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Missed pairs (${missedPairs.length}):',
                style: textTheme.labelMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final pair in missedPairs)
                    ActionChip(
                      backgroundColor: polarity.antonymContainer,
                      label: Text(
                        '${pair.word} ↔ ${pair.antonym}',
                        style: textTheme.labelSmall?.copyWith(
                          color: polarity.onAntonymContainer,
                        ),
                      ),
                      onPressed: () => PairDetailScreen.show(context, pair),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
