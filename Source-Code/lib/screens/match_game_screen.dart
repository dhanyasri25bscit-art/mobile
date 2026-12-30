import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import 'practice_result_screen.dart';

class MatchGameScreen extends StatefulWidget {
  const MatchGameScreen({
    super.key,
    required this.pairs,
    required this.scopeLabel,
    this.topicId,
    this.shuffleTiles = true,
    this.onSessionFinished,
  });

  final List<AntonymPair> pairs;
  final String scopeLabel;
  final String? topicId;
  final bool shuffleTiles;
  final ValueChanged<PracticeSession>? onSessionFinished;

  @override
  State<MatchGameScreen> createState() => _MatchGameScreenState();
}

class _MatchGameScreenState extends State<MatchGameScreen>
    with SingleTickerProviderStateMixin {
  late List<AntonymPair> _wordOrder;
  late List<AntonymPair> _antonymOrder;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeOffset;

  Timer? _timer;
  int _elapsedSeconds = 0;
  int _moves = 0;

  String? _selectedWordPairId;
  String? _selectedAntonymPairId;
  String? _mismatchWordPairId;
  String? _mismatchAntonymPairId;

  final Set<String> _matchedPairIds = {};
  final Set<String> _missedPairIds = {};
  AntonymPair? _lastMatchedPair;
  PracticeSession? _completedSession;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _shakeOffset = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -7), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -7, end: 7), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 7, end: -5), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -5, end: 5), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 5, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeOut));

    _setupBoard();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _setupBoard() {
    final random = Random();
    _wordOrder = List<AntonymPair>.from(widget.pairs);
    _antonymOrder = List<AntonymPair>.from(widget.pairs);
    if (widget.shuffleTiles) {
      _wordOrder.shuffle(random);
      _antonymOrder.shuffle(random);
    }
    _selectedWordPairId = null;
    _selectedAntonymPairId = null;
    _mismatchWordPairId = null;
    _mismatchAntonymPairId = null;
    _matchedPairIds.clear();
    _missedPairIds.clear();
    _lastMatchedPair = null;
    _moves = 0;
    _elapsedSeconds = 0;
    _completedSession = null;
    _saving = false;
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _completedSession != null) return;
      setState(() => _elapsedSeconds += 1);
    });
  }

  void _replay() {
    setState(_setupBoard);
    _startTimer();
  }

  void _tapWord(String pairId) {
    if (_matchedPairIds.contains(pairId) || _mismatchWordPairId != null) return;
    setState(() {
      _selectedWordPairId = _selectedWordPairId == pairId ? null : pairId;
    });
    _evaluateSelection();
  }

  void _tapAntonym(String pairId) {
    if (_matchedPairIds.contains(pairId) || _mismatchAntonymPairId != null) return;
    setState(() {
      _selectedAntonymPairId = _selectedAntonymPairId == pairId ? null : pairId;
    });
    _evaluateSelection();
  }

  void _evaluateSelection() {
    final wordId = _selectedWordPairId;
    final antonymId = _selectedAntonymPairId;
    if (wordId == null || antonymId == null) return;

    setState(() => _moves += 1);

    if (wordId == antonymId) {
      final matched = widget.pairs.firstWhere((pair) => pair.id == wordId);
      setState(() {
        _matchedPairIds.add(wordId);
        _lastMatchedPair = matched;
        _selectedWordPairId = null;
        _selectedAntonymPairId = null;
      });
      if (_matchedPairIds.length == widget.pairs.length) {
        _finishGame();
      }
    } else {
      _missedPairIds.add(wordId);
      _missedPairIds.add(antonymId);
      setState(() {
        _mismatchWordPairId = wordId;
        _mismatchAntonymPairId = antonymId;
        _selectedWordPairId = null;
        _selectedAntonymPairId = null;
      });
      _shakeController.forward(from: 0).whenComplete(() {
        if (!mounted) return;
        setState(() {
          _mismatchWordPairId = null;
          _mismatchAntonymPairId = null;
        });
      });
    }
  }

  Future<void> _finishGame() async {
    if (_saving) return;
    _timer?.cancel();
    _saving = true;

    final controller = AntoraScope.of(context);
    final practicedIds = widget.pairs.map((p) => p.id).toList();
    final previouslyMastered = practicedIds
        .where((id) => controller.progressFor(id).masteryLevel == MasteryLevel.mastered)
        .toSet();

    final session = await controller.recordPracticeSession(
      mode: PracticeMode.matchOpposites,
      topicId: widget.topicId,
      practicedPairIds: practicedIds,
      missedPairIds: _missedPairIds.toList(),
    );

    if (!mounted) return;
    if (widget.onSessionFinished != null) {
      widget.onSessionFinished!(session);
      return;
    }

    final newlyMastered = practicedIds
        .where((id) =>
            !previouslyMastered.contains(id) &&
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

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    if (widget.pairs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Match Opposites')),
        body: const Center(child: Text('No pairs available to match.')),
      );
    }

    if (_completedSession != null) {
      final session = _completedSession!;
      final percent = (session.accuracy * 100).round();
      return Scaffold(
        appBar: AppBar(title: const Text('Match Complete')),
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
                      Icons.celebration_rounded,
                      size: 56,
                      color: polarity.mastered,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('All Pairs Matched!', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${widget.pairs.length} pairs · $_moves moves · ${_formatTime(_elapsedSeconds)} · $percent% clean accuracy',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _replay,
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Play Again'),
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

    final progress = _matchedPairIds.length / widget.pairs.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scopeLabel),
        actions: [
          IconButton(
            onPressed: _replay,
            tooltip: 'Replay board',
            icon: const Icon(Icons.replay_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Timer, Move Counter & Matched Progress ────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xs,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _GameStatPill(
                      icon: Icons.timer_outlined,
                      label: _formatTime(_elapsedSeconds),
                    ),
                    _GameStatPill(
                      icon: Icons.touch_app_outlined,
                      label: '$_moves move${_moves == 1 ? '' : 's'}',
                    ),
                    _GameStatPill(
                      icon: Icons.check_circle_outline_rounded,
                      label: '${_matchedPairIds.length}/${widget.pairs.length}',
                      accent: polarity.mastered,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadius.full,
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: colors.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(polarity.mastered),
                  ),
                ),
              ],
            ),
          ),

          // ── Subtle Explanation Preview Banner ─────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xs,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _lastMatchedPair == null
                  ? Container(
                      key: const ValueKey('hint'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: AppRadius.cardMd,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Text(
                        'Tap a word on the left, then tap its opposite on the right.',
                        style: textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Container(
                      key: ValueKey(_lastMatchedPair!.id),
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: polarity.masteredContainer,
                        borderRadius: AppRadius.cardMd,
                        border: Border.all(
                          color: polarity.mastered.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Matched: ${_capitalize(_lastMatchedPair!.word)} ↔ ${_capitalize(_lastMatchedPair!.antonym)}',
                            style: textTheme.labelLarge?.copyWith(
                              color: polarity.onMasteredContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            _lastMatchedPair!.simpleExplanation,
                            style: textTheme.bodySmall?.copyWith(
                              color: polarity.onMasteredContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),

          // ── Two-Column Shuffled Word / Antonym Board ──────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'WORDS',
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          color: polarity.wordAccent,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'ANTONYMS',
                        textAlign: TextAlign.center,
                        style: textTheme.labelSmall?.copyWith(
                          color: polarity.antonymAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          for (final pair in _wordOrder) ...[
                            _MatchTile(
                              label: _capitalize(pair.word),
                              isLeft: true,
                              isMatched: _matchedPairIds.contains(pair.id),
                              isSelected: _selectedWordPairId == pair.id,
                              isMismatched: _mismatchWordPairId == pair.id,
                              shakeAnimation: _shakeOffset,
                              onTap: () => _tapWord(pair.id),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        children: [
                          for (final pair in _antonymOrder) ...[
                            _MatchTile(
                              label: _capitalize(pair.antonym),
                              isLeft: false,
                              isMatched: _matchedPairIds.contains(pair.id),
                              isSelected: _selectedAntonymPairId == pair.id,
                              isMismatched: _mismatchAntonymPairId == pair.id,
                              shakeAnimation: _shakeOffset,
                              onTap: () => _tapAntonym(pair.id),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    required this.label,
    required this.isLeft,
    required this.isMatched,
    required this.isSelected,
    required this.isMismatched,
    required this.shakeAnimation,
    required this.onTap,
  });

  final String label;
  final bool isLeft;
  final bool isMatched;
  final bool isSelected;
  final bool isMismatched;
  final Animation<double> shakeAnimation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final accent = isLeft ? polarity.wordAccent : polarity.antonymAccent;
    final selectedBg = isLeft ? polarity.wordContainer : polarity.antonymContainer;
    final selectedFg =
        isLeft ? polarity.onWordContainer : polarity.onAntonymContainer;

    var bg = colors.surface;
    var fg = colors.onSurface;
    var border = colors.outlineVariant;
    var borderWidth = 1.0;

    if (isMatched) {
      bg = polarity.masteredContainer;
      fg = polarity.onMasteredContainer;
      border = polarity.mastered.withValues(alpha: 0.45);
    } else if (isMismatched) {
      bg = colors.errorContainer;
      fg = colors.onErrorContainer;
      border = colors.error;
      borderWidth = 1.8;
    } else if (isSelected) {
      bg = selectedBg;
      fg = selectedFg;
      border = accent;
      borderWidth = 2.0;
    }

    final tile = Semantics(
      button: !isMatched,
      selected: isSelected,
      label:
          '$label, ${isLeft ? 'word' : 'antonym'}${isMatched ? ', matched' : isMismatched ? ', mismatch' : ''}',
      child: Material(
        color: bg,
        borderRadius: AppRadius.cardMd,
        child: InkWell(
          onTap: isMatched ? null : onTap,
          borderRadius: AppRadius.cardMd,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget + 10,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.cardMd,
              border: Border.all(color: border, width: borderWidth),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: textTheme.titleSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isMatched)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: polarity.mastered,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!isMismatched) return tile;

    return AnimatedBuilder(
      animation: shakeAnimation,
      builder: (context, child) => Transform.translate(
        offset: Offset(shakeAnimation.value, 0),
        child: child,
      ),
      child: tile,
    );
  }
}

class _GameStatPill extends StatelessWidget {
  const _GameStatPill({
    required this.icon,
    required this.label,
    this.accent,
  });

  final IconData icon;
  final String label;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final color = accent ?? colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.full,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: textTheme.labelMedium?.copyWith(color: color)),
        ],
      ),
    );
  }
}
