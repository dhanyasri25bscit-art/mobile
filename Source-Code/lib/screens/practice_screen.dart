import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Practice', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Interactive exercises to strengthen everyday recall',
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xxl),
          const Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text('Interactive quizzes, matching, and flashcards will appear here.'),
            ),
          ),
        ],
      ),
    );
  }
}
