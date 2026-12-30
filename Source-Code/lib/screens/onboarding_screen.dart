import 'package:material_ui/material_ui.dart';

import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';

/// Optional, skippable 3-step walkthrough introducing Antora's core loop:
/// Visualize → Practice → Build Reference.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.onComplete});

  final VoidCallback? onComplete;

  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const OnboardingScreen(),
      ),
    );
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final controller = AntoraScope.of(context);
    if (!controller.settings.onboardingDone) {
      await controller.updateSettings(
        controller.settings.copyWith(onboardingDone: true),
      );
    }
    if (!mounted) return;
    if (widget.onComplete != null) {
      widget.onComplete!();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final steps = [
      _OnboardingStepData(
        badge: 'STEP 1 OF 3 · VISUALIZE',
        title: 'See opposites clearly',
        description:
            'Every pair contrasts word and antonym side by side with polarity colors, gradable scale markers, plain explanations, and real everyday sentences.',
        icon: Icons.compare_arrows_rounded,
        accent: polarity.wordAccent,
        container: polarity.wordContainer,
        example: 'Expand  ↔  Shrink',
        exampleNote: 'Grow larger in size or scope vs. become smaller.',
      ),
      _OnboardingStepData(
        badge: 'STEP 2 OF 3 · PRACTICE',
        title: 'Build natural recall',
        description:
            'Switch between Context Quiz, Match Opposites, and Flashcard Flip across any topic, bookmarked list, or weak pairs that need review.',
        icon: Icons.quiz_outlined,
        accent: polarity.mastered,
        container: polarity.masteredContainer,
        example: '5 · 10 · 15 pairs',
        exampleNote: 'Short daily sessions keep your streak growing effortlessly.',
      ),
      _OnboardingStepData(
        badge: 'STEP 3 OF 3 · BUILD REFERENCE',
        title: 'Create a reusable library',
        description:
            'Bookmark tricky pairs, write personal memory cues, add your own custom words, and copy clean plain-text or Markdown lists anytime.',
        icon: Icons.bookmarks_outlined,
        accent: polarity.antonymAccent,
        container: polarity.antonymContainer,
        example: 'Save · Note · Export',
        exampleNote: 'Always ready when you are reading, writing, or speaking.',
      ),
    ];

    final isLast = _pageIndex == steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _finish,
          tooltip: 'Close walkthrough',
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          if (!isLast)
            TextButton(
              onPressed: _finish,
              child: const Text('Skip'),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: steps.length,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                itemBuilder: (context, index) => _OnboardingPage(data: steps[index]),
              ),
            ),

            // ── Page Indicator Dots ─────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < steps.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    width: i == _pageIndex ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _pageIndex
                          ? steps[_pageIndex].accent
                          : colors.outlineVariant,
                      borderRadius: AppRadius.full,
                    ),
                  ),
              ],
            ),

            // ── Bottom Navigation Buttons ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Row(
                children: [
                  if (_pageIndex > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          );
                        },
                        child: const Text('Back'),
                      ),
                    )
                  else
                    const Spacer(),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: steps[_pageIndex].accent,
                      ),
                      onPressed: () {
                        if (isLast) {
                          _finish();
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          );
                        }
                      },
                      child: Text(isLast ? 'Get Started' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                'You can replay this walkthrough anytime in Settings.',
                style: textTheme.labelSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStepData {
  const _OnboardingStepData({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.container,
    required this.example,
    required this.exampleNote,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final Color container;
  final String example;
  final String exampleNote;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingStepData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: AppSpacing.screenPadding,
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: 108,
            height: 108,
            decoration: BoxDecoration(
              color: data.container,
              borderRadius: AppRadius.cardXl,
            ),
            child: Icon(data.icon, size: 52, color: data.accent),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            data.badge,
            style: textTheme.labelSmall?.copyWith(color: data.accent),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            data.title,
            style: textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            data.description,
            style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxl),
          Card(
            color: data.container.withValues(alpha: 0.65),
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                children: [
                  Text(
                    data.example,
                    style: textTheme.titleLarge?.copyWith(color: data.accent),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    data.exampleNote,
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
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
