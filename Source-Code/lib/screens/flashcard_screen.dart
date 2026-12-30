import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/antonym_visualizer.dart';
import 'practice_result_screen.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({
    super.key,
    required this.pairs,
    required this.scopeLabel,
    this.topicId,
    this.onSessionFinished,
  });

  final List<AntonymPair> pairs;
  final String scopeLabel;
  final String? topicId;
  final ValueChanged<PracticeSession>? onSessionFinished;

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController;
  late final Animation<double> _flipAnimation;

  final Set<String> _initiallyMasteredIds = {};
  bool _capturedInitialMastery = false;
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool _saving = false;
  final List<String> _missedPairIds = [];
  int _gotItCount = 0;
  PracticeSession? _completedSession;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_capturedInitialMastery) {
      final controller = AntoraScope.of(context);
      for (final pair in widget.pairs) {
        if (controller.progressFor(pair.id).masteryLevel == MasteryLevel.mastered) {
          _initiallyMasteredIds.add(pair.id);
        }
      }
      _capturedInitialMastery = true;
    }
  }

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _flipAnimation = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  Future<void> _assess({required bool gotIt}) async {
    if (_saving || _currentIndex >= widget.pairs.length) return;
    final controller = AntoraScope.of(context);
    final pair = widget.pairs[_currentIndex];

    await controller.setMasteryLevel(
      pair.id,
      gotIt ? MasteryLevel.mastered : MasteryLevel.learning,
    );

    if (gotIt) {
      _gotItCount += 1;
    } else {
      _missedPairIds.add(pair.id);
    }

    if (!mounted) return;

    if (_currentIndex < widget.pairs.length - 1) {
      _flipController.value = 0;
      setState(() {
        _currentIndex += 1;
        _isFlipped = false;
      });
      return;
    }

    setState(() => _saving = true);
    final practicedIds = widget.pairs.map((p) => p.id).toList();
    final session = await controller.recordPracticeSession(
      mode: PracticeMode.flashcards,
      topicId: widget.topicId,
      practicedPairIds: practicedIds,
      missedPairIds: _missedPairIds,
    );

    if (!mounted) return;
    if (widget.onSessionFinished != null) {
      widget.onSessionFinished!(session);
      return;
    }

    final newlyMastered = practicedIds
        .where((id) =>
            !_initiallyMasteredIds.contains(id) &&
            controller.progressFor(id).masteryLevel == MasteryLevel.mastered)
        .toList(growable: false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => PracticeResultScreen(
          session: session,
          scopeLabel: widget.scopeLabel,
          newlyMasteredPairIds: newlyMastered,
        ),
      ),
    );
  }

  void _restart() {
    _flipController.value = 0;
    setState(() {
      _currentIndex = 0;
      _isFlipped = false;
      _saving = false;
      _missedPairIds.clear();
      _gotItCount = 0;
      _completedSession = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    if (widget.pairs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Flashcards')),
        body: const Center(child: Text('No flashcards available for this scope.')),
      );
    }

    if (_completedSession != null) {
      final percent = (_completedSession!.accuracy * 100).round();
      return Scaffold(
        appBar: AppBar(title: const Text('Flashcards Complete')),
        body: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.style_rounded,
                      size: 56,
                      color: percent >= 75 ? polarity.mastered : polarity.wordAccent,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Review Complete', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Got it: $_gotItCount · Still learning: ${_missedPairIds.length}',
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _restart,
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Review Again'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back to Practice'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final pair = widget.pairs[_currentIndex];
    final progress = controller.progressFor(pair.id);
    final fraction = (_currentIndex + 1) / widget.pairs.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scopeLabel),
        actions: [
          IconButton(
            onPressed: () => controller.toggleBookmark(pair.id),
            tooltip:
                progress.isBookmarked ? 'Remove bookmark' : 'Save to reference',
            icon: Icon(
              progress.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: progress.isBookmarked
                  ? polarity.antonymAccent
                  : colors.onSurface,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Progress Header ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      'Card ${_currentIndex + 1} of ${widget.pairs.length}',
                      style: textTheme.labelMedium,
                    ),
                    Text(
                      'Swipe left / right or tap buttons',
                      style: textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: AppRadius.full,
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(polarity.mastered),
                  ),
                ),
              ],
            ),
          ),

          // ── Swipeable 3D Flip Card ────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Dismissible(
                key: ValueKey('${pair.id}_$_currentIndex'),
                direction: DismissDirection.horizontal,
                confirmDismiss: (direction) async {
                  await _assess(gotIt: direction == DismissDirection.startToEnd);
                  return false;
                },
                background: _SwipeBackdrop(
                  alignment: Alignment.centerLeft,
                  icon: Icons.check_circle_rounded,
                  label: 'Got It',
                  color: polarity.masteredContainer,
                  foreground: polarity.onMasteredContainer,
                ),
                secondaryBackground: _SwipeBackdrop(
                  alignment: Alignment.centerRight,
                  icon: Icons.refresh_rounded,
                  label: 'Still Learning',
                  color: polarity.learningContainer,
                  foreground: polarity.onLearningContainer,
                ),
                child: Semantics(
                  button: true,
                  label: _isFlipped
                      ? 'Flashcard back showing ${pair.word} opposite ${pair.antonym}. Tap to show front.'
                      : 'Flashcard front showing ${pair.word}. Tap to flip and reveal opposite.',
                  child: GestureDetector(
                    onTap: _toggleFlip,
                    child: AnimatedBuilder(
                      animation: _flipAnimation,
                      builder: (context, _) {
                        final angle = _flipAnimation.value * math.pi;
                        final showBack = angle > math.pi / 2;

                        return Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          child: showBack
                              ? Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()..rotateY(math.pi),
                                  child: _FlashcardBack(pair: pair),
                                )
                              : _FlashcardFront(pair: pair),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Self-Assessment Buttons ───────────────────────────────────────
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: _toggleFlip,
                    icon: Icon(
                      _isFlipped ? Icons.flip_to_front_rounded : Icons.flip_rounded,
                      size: 18,
                    ),
                    label: Text(_isFlipped ? 'Show Front' : 'Flip to Reveal Antonym'),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _saving ? null : () => _assess(gotIt: false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: polarity.learning,
                            side: BorderSide(color: polarity.learning),
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Still Learning'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _saving ? null : () => _assess(gotIt: true),
                          style: FilledButton.styleFrom(
                            backgroundColor: polarity.mastered,
                          ),
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Got It'),
                        ),
                      ),
                    ],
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

class _FlashcardFront extends StatelessWidget {
  const _FlashcardFront({required this.pair});

  final AntonymPair pair;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final polarity = context.polarity;

    return Card(
      color: polarity.wordContainer,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardXl,
        side: BorderSide(color: polarity.wordBorder, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.7),
                borderRadius: AppRadius.full,
              ),
              child: Text(
                '${pair.partOfSpeech.label} · ${pair.difficulty.label}',
                style: textTheme.labelMedium?.copyWith(color: polarity.wordAccent),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'WORD',
              style: textTheme.labelSmall?.copyWith(color: polarity.wordAccent),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _capitalize(pair.word),
              style: textTheme.displaySmall?.copyWith(
                color: polarity.onWordContainer,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Container(
              width: double.infinity,
              padding: AppSpacing.compactCardPadding,
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.72),
                borderRadius: AppRadius.cardMd,
              ),
              child: Column(
                children: [
                  Text(
                    'EVERYDAY CUE',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '“${pair.wordExample}”',
                    style: textTheme.bodyMedium?.copyWith(
                      color: polarity.onWordContainer,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.touch_app_outlined, size: 16, color: polarity.wordAccent),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  'Tap card to reveal its opposite',
                  style: textTheme.labelMedium?.copyWith(
                    color: polarity.wordAccent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashcardBack extends StatelessWidget {
  const _FlashcardBack({required this.pair});

  final AntonymPair pair;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final polarity = context.polarity;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardXl,
        side: BorderSide(color: polarity.antonymBorder, width: 1.5),
      ),
      child: SingleChildScrollView(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ANSWER & VISUALIZATION',
              style: textTheme.labelSmall?.copyWith(color: polarity.antonymAccent),
            ),
            const SizedBox(height: AppSpacing.md),
            AntonymVisualizer(pair: pair, compact: true),
            const SizedBox(height: AppSpacing.lg),
            Text('Simple Explanation', style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(pair.simpleExplanation, style: textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            Text('Everyday Examples', style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: AppSpacing.compactCardPadding,
              decoration: BoxDecoration(
                color: polarity.wordContainer,
                borderRadius: AppRadius.cardSm,
              ),
              child: Text(
                '“${pair.wordExample}”',
                style: textTheme.bodySmall?.copyWith(
                  color: polarity.onWordContainer,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: AppSpacing.compactCardPadding,
              decoration: BoxDecoration(
                color: polarity.antonymContainer,
                borderRadius: AppRadius.cardSm,
              ),
              child: Text(
                '“${pair.antonymExample}”',
                style: textTheme.bodySmall?.copyWith(
                  color: polarity.onAntonymContainer,
                ),
              ),
            ),
            if (pair.nuanceNotes.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: polarity.learning,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      pair.nuanceNotes,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SwipeBackdrop extends StatelessWidget {
  const _SwipeBackdrop({
    required this.alignment,
    required this.icon,
    required this.label,
    required this.color,
    required this.foreground,
  });

  final Alignment alignment;
  final IconData icon;
  final String label;
  final Color color;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.cardXl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: foreground, size: 32),
          const SizedBox(height: AppSpacing.xs),
          Text(label, style: textTheme.labelLarge?.copyWith(color: foreground)),
        ],
      ),
    );
  }
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}
