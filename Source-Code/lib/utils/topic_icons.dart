import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Resolves serialized topic icon names to Material icons.
IconData topicIconData(String iconName) {
  return switch (iconName) {
    'chat_bubble_outline' => Icons.chat_bubble_outline,
    'mood' => Icons.mood,
    'work_outline' => Icons.work_outline,
    'explore_outlined' => Icons.explore_outlined,
    'schedule' => Icons.schedule,
    'shopping_bag_outlined' => Icons.shopping_bag_outlined,
    'place_outlined' => Icons.place_outlined,
    'bolt' => Icons.bolt,
    _ => Icons.category_outlined,
  };
}

/// Resolves serialized topic color tokens to theme-aware accent colors.
Color topicAccentColor(BuildContext context, String colorToken) {
  final polarity = context.polarity;
  final colors = Theme.of(context).colorScheme;
  return switch (colorToken) {
    'wordAccent' => polarity.wordAccent,
    'antonymAccent' => polarity.antonymAccent,
    'mastered' => polarity.mastered,
    'learning' => polarity.learning,
    _ => colors.primary,
  };
}

/// Resolves serialized topic color tokens to soft container backgrounds.
Color topicContainerColor(BuildContext context, String colorToken) {
  final polarity = context.polarity;
  final colors = Theme.of(context).colorScheme;
  return switch (colorToken) {
    'wordAccent' => polarity.wordContainer,
    'antonymAccent' => polarity.antonymContainer,
    'mastered' => polarity.masteredContainer,
    'learning' => polarity.learningContainer,
    _ => colors.primaryContainer,
  };
}
