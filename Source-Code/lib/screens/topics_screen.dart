import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
          const SizedBox(height: AppSpacing.xxl),
          const Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text('Topic-based antonym collections will appear here.'),
            ),
          ),
        ],
      ),
    );
  }
}
