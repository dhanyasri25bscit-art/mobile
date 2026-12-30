import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onExploreTopics,
    required this.onStartPractice,
  });

  final VoidCallback onExploreTopics;
  final VoidCallback onStartPractice;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Antora', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Language & Communication',
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Container(
            padding: AppSpacing.cardPadding,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [polarity.wordAccent, colors.tertiary],
              ),
              borderRadius: AppRadius.cardXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MASTER ANTONYMS',
                  style: textTheme.labelSmall?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Learn opposites through simple steps and everyday context',
                  style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: onStartPractice,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: polarity.wordAccent,
                      ),
                      icon: const Icon(Icons.quiz),
                      label: const Text('Start practice'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onExploreTopics,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      icon: const Icon(Icons.category_outlined),
                      label: const Text('Explore topics'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: AppSpacing.compactCardPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: AppSpacing.compactCardPadding,
                      decoration: BoxDecoration(
                        color: polarity.wordContainer,
                        borderRadius: AppRadius.cardMd,
                        border: Border.all(color: polarity.wordBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WORD',
                            style: textTheme.labelSmall?.copyWith(color: polarity.wordAccent),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Expand',
                            style: textTheme.titleLarge?.copyWith(color: polarity.onWordContainer),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: polarity.bridgeSurface,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.swap_horiz,
                        size: 20,
                        color: polarity.onBridgeSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: AppSpacing.compactCardPadding,
                      decoration: BoxDecoration(
                        color: polarity.antonymContainer,
                        borderRadius: AppRadius.cardMd,
                        border: Border.all(color: polarity.antonymBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ANTONYM',
                            style: textTheme.labelSmall?.copyWith(color: polarity.antonymAccent),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Shrink',
                            style: textTheme.titleLarge?.copyWith(
                              color: polarity.onAntonymContainer,
                            ),
                          ),
                        ],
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
