import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ReferenceScreen extends StatelessWidget {
  const ReferenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Reference', style: textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Your reusable personal antonym library',
            style: textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xxl),
          const Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Text('Saved pairs, notes, and custom entries will appear here.'),
            ),
          ),
        ],
      ),
    );
  }
}
