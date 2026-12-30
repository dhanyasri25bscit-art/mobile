import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

/// Quick-reference guide explaining the main types of antonyms and common prefixes.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Scaffold(
      appBar: AppBar(title: const Text('Antonym Guide')),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text(
            'Understand how opposites work in everyday English so you can choose the clearest word every time.',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xl),
          _GuideTypeCard(
            title: 'Gradable Antonyms',
            badge: 'SCALE',
            description:
                'Two ends of a continuous scale with middle levels in between. You can use words like "very", "slightly", or "fairly".',
            examples: const [
              ('warm', 'cold', 'cool / lukewarm sit in between'),
              ('bright', 'dim', 'softly lit sits in between'),
              ('cheap', 'expensive', 'affordable sits in between'),
            ],
            accent: polarity.wordAccent,
            container: polarity.wordContainer,
            border: polarity.wordBorder,
          ),
          const SizedBox(height: AppSpacing.md),
          _GuideTypeCard(
            title: 'Complementary Antonyms',
            badge: 'EITHER / OR',
            description:
                'Exact opposites where one rules out the other—there is usually no middle ground.',
            examples: const [
              ('optional', 'mandatory', 'either required or a choice'),
              ('temporary', 'permanent', 'short-term vs. indefinite'),
              ('visible', 'invisible', 'either seen or not seen'),
            ],
            accent: polarity.antonymAccent,
            container: polarity.antonymContainer,
            border: polarity.antonymBorder,
          ),
          const SizedBox(height: AppSpacing.md),
          _GuideTypeCard(
            title: 'Relational Antonyms',
            badge: 'TWO SIDES',
            description:
                'Pairs that describe the same event or relationship from two opposite perspectives.',
            examples: const [
              ('buy', 'sell', 'one pays money, one receives money'),
              ('borrow', 'lend', 'take temporarily vs. give temporarily'),
              ('ask', 'answer', 'request vs. reply'),
            ],
            accent: polarity.mastered,
            container: polarity.masteredContainer,
            border: polarity.mastered.withValues(alpha: 0.35),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text('Common Negative Prefixes', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Many everyday opposites are built by adding a short prefix to the front of a word.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          const _PrefixCard(
            prefix: 'un-',
            rule: 'Most common prefix for adjectives and reversing verbs.',
            examples: 'certain → uncertain · pack → unpack · lock → unlock',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _PrefixCard(
            prefix: 'in-',
            rule: 'Frequent in neutral, everyday, and formal descriptions.',
            examples: 'direct → indirect · accurate → inaccurate · visible → invisible',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _PrefixCard(
            prefix: 'im-',
            rule: 'Used before words starting with p, b, or m.',
            examples: 'patient → impatient · polite → impolite',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _PrefixCard(
            prefix: 'dis-',
            rule: 'Common for attitudes, agreement, and opposite actions.',
            examples: 'agree → disagree · honest → dishonest · connect → disconnect',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _PrefixCard(
            prefix: 'ir- / il-',
            rule: 'Used before words starting with r (ir-) or l (il-).',
            examples: 'regular → irregular · relevant → irrelevant · legal → illegal',
          ),
        ],
      ),
    );
  }
}

class _GuideTypeCard extends StatelessWidget {
  const _GuideTypeCard({
    required this.title,
    required this.badge,
    required this.description,
    required this.examples,
    required this.accent,
    required this.container,
    required this.border,
  });

  final String title;
  final String badge;
  final String description;
  final List<(String, String, String)> examples;
  final Color accent;
  final Color container;
  final Color border;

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
                Expanded(child: Text(title, style: textTheme.titleLarge)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: container,
                    borderRadius: AppRadius.full,
                    border: Border.all(color: border),
                  ),
                  child: Text(
                    badge,
                    style: textTheme.labelSmall?.copyWith(color: accent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(description, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            for (final (word, antonym, note) in examples)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  children: [
                    Icon(Icons.swap_horiz, size: 16, color: accent),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: textTheme.bodySmall,
                          children: [
                            TextSpan(
                              text: '$word ↔ $antonym',
                              style: textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            TextSpan(text: ' — $note'),
                          ],
                        ),
                      ),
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

class _PrefixCard extends StatelessWidget {
  const _PrefixCard({
    required this.prefix,
    required this.rule,
    required this.examples,
  });

  final String prefix;
  final String rule;
  final String examples;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Card(
      child: Padding(
        padding: AppSpacing.compactCardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 64),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: polarity.wordContainer,
                borderRadius: AppRadius.cardSm,
                border: Border.all(color: polarity.wordBorder),
              ),
              child: Text(
                prefix,
                textAlign: TextAlign.center,
                style: textTheme.labelLarge?.copyWith(color: polarity.wordAccent),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rule, style: textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    examples,
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: polarity.antonymAccent,
                    ),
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

/// Counts pairs per [DifficultyLevel] for compact topic breakdowns.
Map<DifficultyLevel, int> countByDifficulty(List<AntonymPair> pairs) {
  var beginner = 0;
  var intermediate = 0;
  var advanced = 0;
  for (final pair in pairs) {
    switch (pair.difficulty) {
      case DifficultyLevel.beginner:
        beginner++;
      case DifficultyLevel.intermediate:
        intermediate++;
      case DifficultyLevel.advanced:
        advanced++;
    }
  }
  return {
    DifficultyLevel.beginner: beginner,
    DifficultyLevel.intermediate: intermediate,
    DifficultyLevel.advanced: advanced,
  };
}
