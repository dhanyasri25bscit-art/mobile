import 'package:material_ui/material_ui.dart';

import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _startResetFlow(
    BuildContext context,
    AntoraController controller,
  ) async {
    var includeCustomPairs = false;

    // Step 1: Warning & scope selection
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Reset learning progress?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This clears your mastery levels, bookmarks, personal notes, practice history, and streak stats.',
              ),
              const SizedBox(height: AppSpacing.md),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: includeCustomPairs,
                title: const Text('Also delete my custom antonym pairs'),
                onChanged: (value) {
                  setDialogState(() => includeCustomPairs = value ?? false);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton.tonal(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );

    if (proceed != true || !context.mounted) return;

    // Step 2: Final confirmation
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm permanent reset'),
        content: Text(
          includeCustomPairs
              ? 'All progress, history, streaks, and custom pairs will be permanently erased. This cannot be undone.'
              : 'All progress, history, and streaks will be permanently erased. Your custom pairs will be kept. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep Data'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await controller.resetProgress(includeCustomPairs: includeCustomPairs);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Learning progress has been reset.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;
    final settings = controller.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: AppSpacing.responsivePadding(context),
        children: [
          // ── Appearance ────────────────────────────────────────────────────
          Text('Appearance', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: AppSpacing.compactCardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme Mode', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_outlined, size: 18),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined, size: 18),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined, size: 18),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (selection) {
                        controller.updateSettings(
                          settings.copyWith(themeMode: selection.first),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Daily Practice Goal Stepper ───────────────────────────────────
          Text('Practice Goal', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Card(
            child: Padding(
              padding: AppSpacing.compactCardPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily Goal', style: textTheme.titleMedium),
                        Text(
                          'Target pairs to practice each day',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: settings.dailyGoal <= 5
                        ? null
                        : () => controller.updateSettings(
                              settings.copyWith(dailyGoal: settings.dailyGoal - 5),
                            ),
                    tooltip: 'Decrease daily goal',
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    child: Text(
                      '${settings.dailyGoal}',
                      style: textTheme.titleLarge?.copyWith(color: polarity.wordAccent),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: settings.dailyGoal >= 50
                        ? null
                        : () => controller.updateSettings(
                              settings.copyWith(dailyGoal: settings.dailyGoal + 5),
                            ),
                    tooltip: 'Increase daily goal',
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Accessibility ─────────────────────────────────────────────────
          Text('Accessibility', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.format_size_rounded),
                  title: const Text('Large Text'),
                  subtitle: const Text('Increase reading scale across Antora'),
                  value: settings.largeText,
                  onChanged: (value) {
                    controller.updateSettings(settings.copyWith(largeText: value));
                  },
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.contrast_rounded),
                  title: const Text('High Contrast'),
                  subtitle: const Text('Sharper borders and stronger polarity colors'),
                  value: settings.highContrast,
                  onChanged: (value) {
                    controller.updateSettings(settings.copyWith(highContrast: value));
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Learning & Info ───────────────────────────────────────────────
          Text('Resources & Data', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.insights_rounded),
                  title: const Text('Progress & Practice History'),
                  subtitle: const Text('View 7-day activity and past sessions'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => HistoryScreen.show(context),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.explore_outlined),
                  title: const Text('Replay Quick Tour'),
                  subtitle: const Text('Visualize → Practice → Build Reference'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => OnboardingScreen.show(context),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(Icons.restart_alt_rounded, color: colors.error),
                  title: Text(
                    'Reset Progress',
                    style: TextStyle(color: colors.error, fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text('Clear saved mastery, history, and streak data'),
                  onTap: () => _startResetFlow(context, controller),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
