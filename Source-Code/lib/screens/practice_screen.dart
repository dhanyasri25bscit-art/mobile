import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import 'flashcard_screen.dart';
import 'history_screen.dart';
import 'match_game_screen.dart';
import 'quiz_screen.dart';

/// Describes a configured practice session ready to launch.
@immutable
class PracticeLaunchConfig {
  const PracticeLaunchConfig({
    required this.mode,
    required this.scopeLabel,
    required this.pairs,
    this.topicId,
  });

  final PracticeMode mode;
  final String scopeLabel;
  final List<AntonymPair> pairs;
  final String? topicId;
}

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    this.initialTopicId,
    this.onStartSession,
  });

  /// Optional topic ID used when launched from "Practice This Topic".
  final String? initialTopicId;

  /// Optional handler invoked when the user starts a configured practice session.
  final ValueChanged<PracticeLaunchConfig>? onStartSession;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

enum _ScopeKind { allTopics, bookmarked, needsReview, topic }

class _PracticeScreenState extends State<PracticeScreen> {
  PracticeMode _selectedMode = PracticeMode.contextQuiz;
  _ScopeKind _scopeKind = _ScopeKind.allTopics;
  String? _selectedTopicId;
  int _sessionLength = 10;

  @override
  void initState() {
    super.initState();
    _applyInitialTopic(widget.initialTopicId);
  }

  @override
  void didUpdateWidget(covariant PracticeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTopicId != oldWidget.initialTopicId) {
      _applyInitialTopic(widget.initialTopicId);
    }
  }

  void _applyInitialTopic(String? topicId) {
    if (topicId != null && topicId.isNotEmpty) {
      _scopeKind = _ScopeKind.topic;
      _selectedTopicId = topicId;
    }
  }

  List<AntonymPair> _resolvePool(AntoraController controller) {
    return switch (_scopeKind) {
      _ScopeKind.allTopics => controller.allPairs,
      _ScopeKind.bookmarked => controller.bookmarkedPairs,
      _ScopeKind.needsReview => controller.weakPairs,
      _ScopeKind.topic => _selectedTopicId == null
          ? controller.allPairs
          : controller.pairsForTopic(_selectedTopicId!),
    };
  }

  String _scopeLabel(AntoraController controller) {
    return switch (_scopeKind) {
      _ScopeKind.allTopics => 'All Topics',
      _ScopeKind.bookmarked => 'Bookmarked',
      _ScopeKind.needsReview => 'Needs Review',
      _ScopeKind.topic =>
        controller.topicById(_selectedTopicId ?? '')?.name ?? 'Selected Topic',
    };
  }

  void _handleStart(AntoraController controller, List<AntonymPair> pool) {
    if (pool.isEmpty) return;

    final selected = pool.take(_sessionLength).toList(growable: false);
    final config = PracticeLaunchConfig(
      mode: _selectedMode,
      scopeLabel: _scopeLabel(controller),
      pairs: selected,
      topicId: _scopeKind == _ScopeKind.topic ? _selectedTopicId : null,
    );

    if (widget.onStartSession != null) {
      widget.onStartSession!(config);
      return;
    }

    if (config.mode == PracticeMode.contextQuiz) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => QuizScreen(
            pairs: config.pairs,
            scopeLabel: config.scopeLabel,
            topicId: config.topicId,
          ),
        ),
      );
      return;
    }

    if (config.mode == PracticeMode.matchOpposites) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MatchGameScreen(
            pairs: config.pairs,
            scopeLabel: config.scopeLabel,
            topicId: config.topicId,
          ),
        ),
      );
      return;
    }

    if (config.mode == PracticeMode.flashcards) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FlashcardScreen(
            pairs: config.pairs,
            scopeLabel: config.scopeLabel,
            topicId: config.topicId,
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${config.mode.label} ready: ${config.pairs.length} pairs from ${config.scopeLabel}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final pool = _resolvePool(controller);
    final effectiveCount =
        pool.length < _sessionLength ? pool.length : _sessionLength;
    final scopeLabel = _scopeLabel(controller);
    final history = controller.practiceHistory;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.responsivePadding(context),
        children: [
          Text('Practice', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Interactive exercises to strengthen everyday recall',
            style: textTheme.titleSmall,
          ),
          if (_scopeKind == _ScopeKind.topic && _selectedTopicId != null) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: const Icon(Icons.filter_alt_outlined, size: 16),
                label: Text('Filtered: $scopeLabel'),
                onDeleted: () => setState(() {
                  _scopeKind = _ScopeKind.allTopics;
                  _selectedTopicId = null;
                }),
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.xl),

          // ── 1. Practice Mode Selector ─────────────────────────────────────
          Text('1. Choose Mode', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          _ModeCard(
            mode: PracticeMode.contextQuiz,
            title: 'Context Quiz',
            subtitle: 'Multiple choice & fill-in-the-blank in everyday sentences',
            icon: Icons.quiz_outlined,
            accent: polarity.wordAccent,
            container: polarity.wordContainer,
            selected: _selectedMode == PracticeMode.contextQuiz,
            onTap: () => setState(() => _selectedMode = PracticeMode.contextQuiz),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ModeCard(
            mode: PracticeMode.matchOpposites,
            title: 'Match Opposites',
            subtitle: 'Tap matching word and antonym pairs with live feedback',
            icon: Icons.compare_arrows_rounded,
            accent: polarity.antonymAccent,
            container: polarity.antonymContainer,
            selected: _selectedMode == PracticeMode.matchOpposites,
            onTap: () =>
                setState(() => _selectedMode = PracticeMode.matchOpposites),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ModeCard(
            mode: PracticeMode.flashcards,
            title: 'Flashcard Flip',
            subtitle: 'Flip cards and mark each pair Still Learning or Got It',
            icon: Icons.style_outlined,
            accent: polarity.mastered,
            container: polarity.masteredContainer,
            selected: _selectedMode == PracticeMode.flashcards,
            onTap: () => setState(() => _selectedMode = PracticeMode.flashcards),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── 2. Scope Selector ─────────────────────────────────────────────
          Text('2. Choose Scope', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ChoiceChip(
                label: Text('All Topics (${controller.allPairs.length})'),
                selected: _scopeKind == _ScopeKind.allTopics,
                onSelected: (_) => setState(() {
                  _scopeKind = _ScopeKind.allTopics;
                  _selectedTopicId = null;
                }),
              ),
              ChoiceChip(
                label: Text('Bookmarked (${controller.bookmarkedPairs.length})'),
                selected: _scopeKind == _ScopeKind.bookmarked,
                onSelected: (_) => setState(() {
                  _scopeKind = _ScopeKind.bookmarked;
                  _selectedTopicId = null;
                }),
              ),
              ChoiceChip(
                label: Text('Needs Review (${controller.weakPairs.length})'),
                selected: _scopeKind == _ScopeKind.needsReview,
                onSelected: (_) => setState(() {
                  _scopeKind = _ScopeKind.needsReview;
                  _selectedTopicId = null;
                }),
              ),
              for (final topic in controller.topics)
                ChoiceChip(
                  label: Text(topic.name),
                  selected: _scopeKind == _ScopeKind.topic &&
                      _selectedTopicId == topic.id,
                  onSelected: (_) => setState(() {
                    _scopeKind = _ScopeKind.topic;
                    _selectedTopicId = topic.id;
                  }),
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── 3. Session Length Selector ────────────────────────────────────
          Text('3. Session Length', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 5, label: Text('5 pairs')),
                ButtonSegment(value: 10, label: Text('10 pairs')),
                ButtonSegment(value: 15, label: Text('15 pairs')),
              ],
              selected: {_sessionLength},
              onSelectionChanged: (selection) {
                setState(() => _sessionLength = selection.first);
              },
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Start Action ──────────────────────────────────────────────────
          if (pool.isEmpty)
            Container(
              padding: AppSpacing.compactCardPadding,
              decoration: BoxDecoration(
                color: polarity.learningContainer,
                borderRadius: AppRadius.cardMd,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: polarity.learning,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'No pairs are in "$scopeLabel" yet. Pick another scope or bookmark pairs first.',
                      style: textTheme.bodySmall?.copyWith(
                        color: polarity.onLearningContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: pool.isEmpty ? null : () => _handleStart(controller, pool),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                pool.isEmpty
                    ? 'Start ${_selectedMode.label}'
                    : 'Start ${_selectedMode.label} ($effectiveCount pairs)',
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ── Compact Recent Practice Summary ───────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Recent Practice', style: textTheme.titleLarge),
              TextButton(
                onPressed: () => HistoryScreen.show(context),
                child: const Text('View history'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (history.isEmpty)
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      color: colors.onSurfaceVariant,
                      size: 28,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('No sessions yet', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            'Complete a short practice session to track scores and build your streak.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: AppSpacing.compactCardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Sessions',
                            value: '${history.length}',
                          ),
                        ),
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Avg Accuracy',
                            value: '${_averageAccuracy(history)}%',
                          ),
                        ),
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Streak',
                            value: '${controller.streakDays}d',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(),
                    for (final session in history.take(3)) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.mode.label,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  Text(
                                    session.topicId == null
                                        ? 'Mixed scope'
                                        : (controller.topicById(session.topicId!)?.name ??
                                            session.topicId!),
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: session.accuracy >= 0.8
                                    ? polarity.masteredContainer
                                    : polarity.learningContainer,
                                borderRadius: AppRadius.full,
                              ),
                              child: Text(
                                '${session.score}/${session.total}',
                                style: textTheme.labelMedium?.copyWith(
                                  color: session.accuracy >= 0.8
                                      ? polarity.onMasteredContainer
                                      : polarity.onLearningContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  int _averageAccuracy(List<PracticeSession> sessions) {
    if (sessions.isEmpty) return 0;
    final sum = sessions.fold<double>(0, (acc, s) => acc + s.accuracy);
    return ((sum / sessions.length) * 100).round();
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.container,
    required this.selected,
    required this.onTap,
  });

  final PracticeMode mode;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color container;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardLg,
        side: BorderSide(
          color: selected ? accent : colors.outlineVariant,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.compactCardPadding,
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: container,
                  borderRadius: AppRadius.cardMd,
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(subtitle, style: textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? accent : colors.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(value, style: textTheme.titleLarge),
        Text(label, style: textTheme.bodySmall),
      ],
    );
  }
}
