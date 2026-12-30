import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

/// Interactive reference guide explaining the three core types of antonyms,
/// all six common negative prefixes, and practical communication tips.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Scaffold(
      appBar: AppBar(title: const Text('Antonym Guide')),
      body: ListView(
        padding: AppSpacing.responsivePadding(context),
        children: [
          Text(
            'Understand how opposites work in everyday English so you can choose the clearest word every time.',
            style: textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xl),

          // ── 1. Types of Antonyms ──────────────────────────────────────────
          Text('Types of Antonyms', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tap any card to expand examples and quick memory cues.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          _InteractiveGuideTypeCard(
            initiallyExpanded: true,
            title: 'Gradable Antonyms',
            badge: 'SCALE',
            anchorPair: 'hot ↔ cold',
            description:
                'Two ends of a continuous scale with middle levels in between. You can use modifiers like "very", "slightly", or "fairly".',
            scaleLabels: const ['freezing', 'cool', 'warm', 'hot'],
            examples: const [
              ('hot', 'cold', 'warm and cool sit in between'),
              ('bright', 'dim', 'softly lit sits in between'),
              ('cheap', 'expensive', 'affordable sits in between'),
            ],
            tip: 'Use a middle word instead of an extreme when you want to sound balanced or polite.',
            accent: polarity.wordAccent,
            container: polarity.wordContainer,
            border: polarity.wordBorder,
          ),
          const SizedBox(height: AppSpacing.md),
          _InteractiveGuideTypeCard(
            title: 'Complementary Antonyms',
            badge: 'EITHER / OR',
            anchorPair: 'open ↔ closed',
            description:
                'Exact opposites where one rules out the other — there is usually no middle ground.',
            examples: const [
              ('open', 'closed', 'a door is either open or closed'),
              ('optional', 'mandatory', 'either a choice or required'),
              ('visible', 'invisible', 'either seen or not seen'),
            ],
            tip: 'Avoid "very" with complementary pairs (say "completely closed", not "very closed").',
            accent: polarity.antonymAccent,
            container: polarity.antonymContainer,
            border: polarity.antonymBorder,
          ),
          const SizedBox(height: AppSpacing.md),
          _InteractiveGuideTypeCard(
            title: 'Relational Antonyms',
            badge: 'TWO SIDES',
            anchorPair: 'buy ↔ sell',
            description:
                'Pairs that describe the exact same event or relationship from two opposite perspectives.',
            examples: const [
              ('buy', 'sell', 'one pays money, the other receives money'),
              ('borrow', 'lend', 'take temporarily vs. give temporarily'),
              ('ask', 'answer', 'request vs. reply'),
            ],
            tip: 'Check who performs the action: you borrow FROM someone, and lend TO someone.',
            accent: polarity.mastered,
            container: polarity.masteredContainer,
            border: polarity.mastered.withValues(alpha: 0.35),
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ── 2. Common Negative Prefixes ───────────────────────────────────
          Text('Common Negative Prefixes', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Tap each prefix to see spelling patterns and everyday pairs.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          const _InteractivePrefixCard(
            prefix: 'un-',
            rule: 'The most common prefix for adjectives and reversing actions.',
            examples: 'certain → uncertain · pack → unpack · lock → unlock',
            watchOut: 'Often reverses verbs (tie/untie) as well as describing states (familiar/unfamiliar).',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _InteractivePrefixCard(
            prefix: 'in-',
            rule: 'Frequent in neutral, everyday, and workplace descriptions.',
            examples: 'direct → indirect · accurate → inaccurate · visible → invisible',
            watchOut: 'Check spelling — some words change to im-, il-, or ir- for smoother pronunciation.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _InteractivePrefixCard(
            prefix: 'im-',
            rule: 'Used before words starting with p, b, or m.',
            examples: 'patient → impatient · polite → impolite · possible → impossible',
            watchOut: 'Think "m before p/b/m" so your tongue transitions naturally.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _InteractivePrefixCard(
            prefix: 'dis-',
            rule: 'Common for agreement, attitudes, and opposite actions.',
            examples: 'agree → disagree · honest → dishonest · connect → disconnect',
            watchOut: 'Usually pairs with opinions and verbs showing reversal or separation.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _InteractivePrefixCard(
            prefix: 'il-',
            rule: 'Used before words starting with the letter l.',
            examples: 'legal → illegal · logical → illogical · literate → illiterate',
            watchOut: 'Notice the double "l" when il- joins the base word.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _InteractivePrefixCard(
            prefix: 'ir-',
            rule: 'Used before words starting with the letter r.',
            examples: 'regular → irregular · relevant → irrelevant · responsible → irresponsible',
            watchOut: 'Notice the double "r" when ir- joins the base word.',
          ),

          const SizedBox(height: AppSpacing.xxl),

          // ── 3. Everyday Communication Tips ────────────────────────────────
          Text('Everyday Communication Tips', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Practical habits for clearer speaking, writing, and listening.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          const _CommunicationTipCard(
            icon: Icons.record_voice_over_outlined,
            title: 'Soften blunt contrasts',
            body:
                'Instead of calling an idea "wrong" or "bad", try milder phrasing like "not quite accurate", "a bit unclear", or "I politely disagree".',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _CommunicationTipCard(
            icon: Icons.tune_rounded,
            title: 'Match the right tone & register',
            body:
                'Everyday talk favors simple pairs (begin/end, cheap/expensive), while work emails fit slightly crisper pairs (commence/conclude, affordable/costly).',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _CommunicationTipCard(
            icon: Icons.swap_calls_rounded,
            title: 'Watch context-dependent opposites',
            body:
                'One word can have different opposites depending on meaning: "light bag ↔ heavy bag", but "light room ↔ dark room".',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _CommunicationTipCard(
            icon: Icons.menu_book_outlined,
            title: 'Learn pairs inside real sentences',
            body:
                'Remembering a short phrase ("arrive early / leave late") builds faster recall than memorizing isolated word lists.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _CommunicationTipCard(
            icon: Icons.bookmarks_outlined,
            title: 'Keep a personal reference',
            body:
                'Bookmark tricky pairs you hear at work or while reading and jot down one personal cue so your library grows with your daily life.',
          ),
        ],
      ),
    );
  }
}

class _InteractiveGuideTypeCard extends StatelessWidget {
  const _InteractiveGuideTypeCard({
    required this.title,
    required this.badge,
    required this.anchorPair,
    required this.description,
    required this.examples,
    required this.tip,
    required this.accent,
    required this.container,
    required this.border,
    this.scaleLabels,
    this.initiallyExpanded = false,
  });

  final String title;
  final String badge;
  final String anchorPair;
  final String description;
  final List<String>? scaleLabels;
  final List<(String, String, String)> examples;
  final String tip;
  final Color accent;
  final Color container;
  final Color border;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final polarity = context.polarity;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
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
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            Text(title, style: textTheme.titleLarge),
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
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xxs),
          child: Text(
            anchorPair,
            style: textTheme.labelMedium?.copyWith(color: accent),
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(description, style: textTheme.bodyMedium),
          ),
          if (scaleLabels != null && scaleLabels!.length >= 2) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: AppRadius.cardMd,
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.full,
                      gradient: LinearGradient(
                        colors: [
                          polarity.wordAccent,
                          polarity.bridgeSurface,
                          polarity.antonymAccent,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final label in scaleLabels!)
                        Text(label, style: textTheme.labelSmall),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          for (final (word, antonym, note) in examples)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(Icons.swap_horiz, size: 16, color: accent),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: textTheme.bodySmall,
                        children: [
                          TextSpan(
                            text: '$word ↔ $antonym',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onSurface,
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
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: container.withValues(alpha: 0.65),
              borderRadius: AppRadius.cardSm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lightbulb_outline_rounded, size: 16, color: accent),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    tip,
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InteractivePrefixCard extends StatelessWidget {
  const _InteractivePrefixCard({
    required this.prefix,
    required this.rule,
    required this.examples,
    required this.watchOut,
  });

  final String prefix;
  final String rule;
  final String examples;
  final String watchOut;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        leading: Container(
          constraints: const BoxConstraints(minWidth: 52),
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
        title: Text(rule, style: textTheme.bodyMedium),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              examples,
              style: textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: polarity.antonymAccent,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              watchOut,
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommunicationTipCard extends StatelessWidget {
  const _CommunicationTipCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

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
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: polarity.learningContainer,
                borderRadius: AppRadius.cardSm,
              ),
              child: Icon(icon, size: 20, color: polarity.learning),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(body, style: textTheme.bodySmall),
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
