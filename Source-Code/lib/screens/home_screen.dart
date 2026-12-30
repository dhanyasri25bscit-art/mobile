import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/topic_icons.dart';
import 'history_screen.dart';
import 'onboarding_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onExploreTopics,
    required this.onStartPractice,
    required this.onOpenReference,
  });

  final VoidCallback onExploreTopics;
  final VoidCallback onStartPractice;
  final VoidCallback onOpenReference;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showPairContext = false;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final pairOfDay = controller.pairOfTheDay;
    final streakDays = controller.streakDays;
    final todayCount = controller.todayPracticeCount;
    final dailyGoal = controller.settings.dailyGoal;
    final goalProgress = dailyGoal == 0 ? 0.0 : (todayCount / dailyGoal).clamp(0.0, 1.0);
    final weakPairs = controller.weakPairs;

    final nextTopic = controller.topics.firstWhere(
      (topic) => controller.topicCompletion(topic.id) < 1.0,
      orElse: () => controller.topics.first,
    );

    return SafeArea(
      child: ListView(
        padding: AppSpacing.responsivePadding(context),
        children: [
          // ── Header with Streak Badge ──────────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _greeting(),
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text('Antora', style: textTheme.headlineMedium),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => SearchScreen.show(context),
                tooltip: 'Search antonyms',
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                onPressed: () => SettingsScreen.show(context),
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined),
              ),
              const SizedBox(width: AppSpacing.xs),
              Semantics(
                label: '$streakDays day practice streak',
                button: true,
                child: InkWell(
                  onTap: () => HistoryScreen.show(context),
                  borderRadius: AppRadius.full,
                  child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: streakDays > 0
                        ? polarity.learningContainer
                        : colors.surfaceContainer,
                    borderRadius: AppRadius.full,
                    border: Border.all(
                      color: streakDays > 0
                          ? polarity.learning.withValues(alpha: 0.35)
                          : colors.outlineVariant,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: streakDays > 0
                            ? polarity.learning
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '$streakDays day${streakDays == 1 ? '' : 's'}',
                        style: textTheme.labelMedium?.copyWith(
                          color: streakDays > 0
                              ? polarity.onLearningContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ),
              ),
            ],
          ),

          if (!controller.settings.onboardingDone) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => OnboardingScreen.show(context),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.explore_outlined, color: polarity.wordAccent),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('New to Antora?', style: textTheme.titleSmall?.copyWith(color: colors.onSurface)),
                            Text('Take the 3-step quick tour', style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => controller.updateSettings(
                          controller.settings.copyWith(onboardingDone: true),
                        ),
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),

          // ── Pair of the Day Interactive Hero Card ─────────────────────────
          if (pairOfDay != null)
            _PairOfDayCard(
              pair: pairOfDay,
              topicName: controller.topicById(pairOfDay.topicId)?.name ?? 'Everyday',
              isBookmarked: controller.progressFor(pairOfDay.id).isBookmarked,
              expanded: _showPairContext,
              onToggleExpand: () => setState(() => _showPairContext = !_showPairContext),
              onToggleBookmark: () => controller.toggleBookmark(pairOfDay.id),
              onPractice: widget.onStartPractice,
            ),

          const SizedBox(height: AppSpacing.lg),

          // ── Daily Practice Goal Card (Ring + Bar) ─────────────────────────
          Semantics(
            label:
                'Daily goal: $todayCount of $dailyGoal pairs practiced, ${(goalProgress * 100).round()} percent complete',
            container: true,
            child: Card(
              child: Padding(
                padding: AppSpacing.compactCardPadding,
                child: Row(
                  children: [
                    SizedBox(
                      width: 62,
                      height: 62,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: goalProgress,
                            strokeWidth: 7,
                            strokeCap: StrokeCap.round,
                            backgroundColor: colors.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              goalProgress >= 1.0
                                  ? polarity.mastered
                                  : polarity.wordAccent,
                            ),
                          ),
                          Text(
                            '${(goalProgress * 100).round()}%',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.sm,
                            children: [
                              Text('Daily Goal', style: textTheme.titleMedium),
                              Text(
                                '$todayCount / $dailyGoal pairs',
                                style: textTheme.labelMedium?.copyWith(
                                  color: goalProgress >= 1.0
                                      ? polarity.mastered
                                      : polarity.wordAccent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            goalProgress >= 1.0
                                ? 'Goal reached — great consistency today!'
                                : '${dailyGoal - todayCount} more to hit your daily target.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ClipRRect(
                            borderRadius: AppRadius.full,
                            child: LinearProgressIndicator(
                              value: goalProgress,
                              minHeight: 6,
                              backgroundColor: colors.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                goalProgress >= 1.0
                                    ? polarity.mastered
                                    : polarity.wordAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // ── Quick Stats Row ───────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.verified_outlined,
                  label: 'Learned',
                  value: '${controller.masteredCount}',
                  accentColor: polarity.mastered,
                  containerColor: polarity.masteredContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.bookmark_outline,
                  label: 'Bookmarked',
                  value: '${controller.bookmarkedPairs.length}',
                  accentColor: polarity.antonymAccent,
                  containerColor: polarity.antonymContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickStatCard(
                  icon: Icons.bolt_outlined,
                  label: 'Today',
                  value: '$todayCount',
                  accentColor: polarity.wordAccent,
                  containerColor: polarity.wordContainer,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ── Horizontal Topic Shortcut Chips ───────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Explore by Topic', style: textTheme.titleLarge),
              TextButton(
                onPressed: widget.onExploreTopics,
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.topics.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final topic = controller.topics[index];
                final accent = topicAccentColor(context, topic.colorToken);
                return ActionChip(
                  avatar: Icon(
                    topicIconData(topic.icon),
                    size: 18,
                    color: accent,
                  ),
                  label: Text(topic.name),
                  onPressed: widget.onExploreTopics,
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ── Continue Learning / Review Weak Pairs Card ────────────────────
          if (weakPairs.isNotEmpty)
            _SmartFocusCard(
              badge: 'NEEDS REVIEW',
              title: 'Review ${weakPairs.length} weak pair${weakPairs.length == 1 ? '' : 's'}',
              subtitle:
                  'Quickly revisit ${weakPairs.take(2).map((p) => '${p.word} ↔ ${p.antonym}').join(', ')} to strengthen recall.',
              buttonLabel: 'Review now',
              icon: Icons.refresh_rounded,
              accent: polarity.antonymAccent,
              container: polarity.antonymContainer,
              onPressed: widget.onStartPractice,
            )
          else
            _SmartFocusCard(
              badge: 'CONTINUE LEARNING',
              title: nextTopic.name,
              subtitle:
                  '${controller.topicMasteredCount(nextTopic.id)} of ${controller.pairsForTopic(nextTopic.id).length} pairs mastered. ${nextTopic.description}',
              buttonLabel: 'Open topics',
              icon: topicIconData(nextTopic.icon),
              accent: polarity.wordAccent,
              container: polarity.wordContainer,
              onPressed: widget.onExploreTopics,
            ),

          const SizedBox(height: AppSpacing.xxl),

          // ── Quick Navigation Actions ──────────────────────────────────────
          Text('Quick Actions', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _QuickNavTile(
                  icon: Icons.category_outlined,
                  label: 'Topics',
                  accent: polarity.wordAccent,
                  onTap: widget.onExploreTopics,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickNavTile(
                  icon: Icons.quiz_outlined,
                  label: 'Practice',
                  accent: polarity.mastered,
                  onTap: widget.onStartPractice,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _QuickNavTile(
                  icon: Icons.bookmarks_outlined,
                  label: 'Reference',
                  accent: polarity.antonymAccent,
                  onTap: widget.onOpenReference,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PairOfDayCard extends StatelessWidget {
  const _PairOfDayCard({
    required this.pair,
    required this.topicName,
    required this.isBookmarked,
    required this.expanded,
    required this.onToggleExpand,
    required this.onToggleBookmark,
    required this.onPractice,
  });

  final AntonymPair pair;
  final String topicName;
  final bool isBookmarked;
  final bool expanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onToggleBookmark;
  final VoidCallback onPractice;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            polarity.wordAccent,
            Color.lerp(polarity.wordAccent, polarity.antonymAccent, 0.32)!,
          ],
        ),
        borderRadius: AppRadius.cardXl,
      ),
      padding: AppSpacing.cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: AppRadius.full,
                  ),
                  child: Text(
                    'PAIR OF THE DAY · $topicName'.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                onPressed: onToggleBookmark,
                constraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                tooltip: isBookmarked ? 'Remove bookmark' : 'Save to reference',
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WORD',
                      style: textTheme.labelSmall?.copyWith(color: Colors.white70),
                    ),
                    Text(
                      _capitalize(pair.word),
                      style: textTheme.headlineMedium?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.swap_horiz, color: Colors.white, size: 22),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'ANTONYM',
                      style: textTheme.labelSmall?.copyWith(color: Colors.white70),
                    ),
                    Text(
                      _capitalize(pair.antonym),
                      style: textTheme.headlineMedium?.copyWith(color: Colors.white),
                      textAlign: TextAlign.end,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            pair.simpleExplanation,
            style: textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.92)),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState:
                expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Container(
                width: double.infinity,
                padding: AppSpacing.compactCardPadding,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: AppRadius.cardMd,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '"${pair.wordExample}"',
                      style: textTheme.bodySmall?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '"${pair.antonymExample}"',
                      style: textTheme.bodySmall?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: onToggleExpand,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: polarity.wordAccent,
                ),
                icon: Icon(expanded ? Icons.expand_less : Icons.auto_stories_outlined),
                label: Text(expanded ? 'Hide examples' : 'See examples'),
              ),
              OutlinedButton.icon(
                onPressed: onPractice,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white70),
                ),
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('Practice'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.containerColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs + 2),
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: AppRadius.cardSm,
              ),
              child: Icon(icon, size: 18, color: accentColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: textTheme.headlineSmall),
            Text(
              label,
              style: textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SmartFocusCard extends StatelessWidget {
  const _SmartFocusCard({
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.icon,
    required this.accent,
    required this.container,
    required this.onPressed,
  });

  final String badge;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final IconData icon;
  final Color accent;
  final Color container;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: container,
                    borderRadius: AppRadius.cardSm,
                  ),
                  child: Icon(icon, color: accent, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(badge, style: textTheme.labelSmall?.copyWith(color: accent)),
                      Text(title, style: textTheme.titleLarge),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(subtitle, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(backgroundColor: accent),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickNavTile extends StatelessWidget {
  const _QuickNavTile({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            children: [
              Icon(icon, color: accent, size: 24),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: textTheme.labelLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
