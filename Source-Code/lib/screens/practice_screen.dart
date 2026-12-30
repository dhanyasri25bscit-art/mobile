import 'package:material_ui/material_ui.dart';

import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, this.initialTopicId});

  /// Optional topic ID used when launched from "Practice This Topic".
  final String? initialTopicId;

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.maybeOf(context);
    final textTheme = Theme.of(context).textTheme;
    final topic = initialTopicId != null && controller != null
        ? controller.topicById(initialTopicId!)
        : null;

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
          if (topic != null) ...[
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: const Icon(Icons.filter_alt_outlined, size: 16),
                label: Text('Filtered: ${topic.name}'),
              ),
            ),
          ],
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
