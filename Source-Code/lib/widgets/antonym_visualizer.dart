import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

/// Reusable visual widget that contrasts a word and its antonym using high-contrast
/// polarity tokens, a directional connector or gradable spectrum bar, and
/// accessible metadata badges.
class AntonymVisualizer extends StatelessWidget {
  const AntonymVisualizer({
    super.key,
    required this.pair,
    this.compact = false,
    this.showMetadataBadges = true,
    this.showNuanceNote = true,
    this.wordLabel = 'WORD',
    this.antonymLabel = 'ANTONYM',
  });

  final AntonymPair pair;
  final bool compact;
  final bool showMetadataBadges;
  final bool showNuanceNote;
  final String wordLabel;
  final String antonymLabel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final polarity = context.polarity;

    final semanticLabel =
        '${pair.word}, opposite of ${pair.antonym}, ${pair.partOfSpeech.label}, '
        '${pair.difficulty.label}'
        '${pair.isGradable ? ', gradable scale opposite' : ''}';

    return Semantics(
      label: semanticLabel,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showMetadataBadges && !compact) ...[
            Wrap(
              spacing: AppSpacing.xs + 2,
              runSpacing: AppSpacing.xs,
              children: [
                _MetaBadge(
                  label: pair.partOfSpeech.label,
                  background: colors.surfaceContainerHigh,
                  foreground: colors.onSurface,
                  icon: Icons.label_outline,
                ),
                _MetaBadge(
                  label: pair.difficulty.label,
                  background: _difficultyBg(polarity, pair.difficulty),
                  foreground: _difficultyFg(polarity, pair.difficulty),
                ),
                _MetaBadge(
                  label: pair.isGradable ? 'Gradable scale' : 'Direct opposite',
                  background: pair.isGradable
                      ? polarity.wordContainer
                      : polarity.bridgeSurface,
                  foreground: pair.isGradable
                      ? polarity.onWordContainer
                      : polarity.onBridgeSurface,
                  icon: pair.isGradable ? Icons.linear_scale : Icons.compare_arrows,
                ),
                if (pair.commonPrefix != null && pair.commonPrefix!.isNotEmpty)
                  _MetaBadge(
                    label: 'Prefix ${pair.commonPrefix}',
                    background: polarity.antonymContainer,
                    foreground: polarity.onAntonymContainer,
                    icon: Icons.text_fields,
                  ),
                if (pair.isCustom)
                  _MetaBadge(
                    label: 'Custom',
                    background: polarity.masteredContainer,
                    foreground: polarity.onMasteredContainer,
                    icon: Icons.edit_note,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // ── Side-by-Side Polarity Contrast ────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _PolarityWordBox(
                  label: wordLabel,
                  word: _capitalize(pair.word),
                  accent: polarity.wordAccent,
                  background: polarity.wordContainer,
                  foreground: polarity.onWordContainer,
                  border: polarity.wordBorder,
                  alignment: CrossAxisAlignment.start,
                  compact: compact,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? AppSpacing.xs + 2 : AppSpacing.sm,
                ),
                child: ExcludeSemantics(
                  child: Container(
                    width: compact ? 30 : 38,
                    height: compact ? 30 : 38,
                    decoration: BoxDecoration(
                      color: polarity.bridgeSurface,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      size: compact ? 18 : 22,
                      color: polarity.onBridgeSurface,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _PolarityWordBox(
                  label: antonymLabel,
                  word: _capitalize(pair.antonym),
                  accent: polarity.antonymAccent,
                  background: polarity.antonymContainer,
                  foreground: polarity.onAntonymContainer,
                  border: polarity.antonymBorder,
                  alignment: CrossAxisAlignment.end,
                  compact: compact,
                ),
              ),
            ],
          ),

          // ── Spectrum Scale Bar (for Gradable Opposites) ───────────────────
          if (!compact) ...[
            const SizedBox(height: AppSpacing.md),
            if (pair.isGradable)
              _GradableSpectrumBar(
                leftWord: pair.word,
                rightWord: pair.antonym,
              )
            else
              _BinaryOppositeIndicator(
                leftWord: pair.word,
                rightWord: pair.antonym,
              ),
          ],

          // ── Optional Nuance Note ──────────────────────────────────────────
          if (showNuanceNote && !compact && pair.nuanceNotes.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: AppRadius.cardSm,
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: polarity.learning,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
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
            ),
          ],
        ],
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  static Color _difficultyBg(PolarityColors polarity, DifficultyLevel level) {
    return switch (level) {
      DifficultyLevel.beginner => polarity.masteredContainer,
      DifficultyLevel.intermediate => polarity.learningContainer,
      DifficultyLevel.advanced => polarity.antonymContainer,
    };
  }

  static Color _difficultyFg(PolarityColors polarity, DifficultyLevel level) {
    return switch (level) {
      DifficultyLevel.beginner => polarity.onMasteredContainer,
      DifficultyLevel.intermediate => polarity.onLearningContainer,
      DifficultyLevel.advanced => polarity.onAntonymContainer,
    };
  }
}

class _PolarityWordBox extends StatelessWidget {
  const _PolarityWordBox({
    required this.label,
    required this.word,
    required this.accent,
    required this.background,
    required this.foreground,
    required this.border,
    required this.alignment,
    required this.compact,
  });

  final String label;
  final String word;
  final Color accent;
  final Color background;
  final Color foreground;
  final Color border;
  final CrossAxisAlignment alignment;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textAlign =
        alignment == CrossAxisAlignment.end ? TextAlign.end : TextAlign.start;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.md : AppSpacing.lg,
        vertical: compact ? AppSpacing.sm + 2 : AppSpacing.md + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: compact ? AppRadius.cardSm : AppRadius.cardMd,
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: accent),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: compact ? AppSpacing.xxs : AppSpacing.xs),
          Text(
            word,
            textAlign: textAlign,
            style: (compact ? textTheme.titleMedium : textTheme.headlineSmall)
                ?.copyWith(color: foreground, fontWeight: FontWeight.w800),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _GradableSpectrumBar extends StatelessWidget {
  const _GradableSpectrumBar({
    required this.leftWord,
    required this.rightWord,
  });

  final String leftWord;
  final String rightWord;

  @override
  Widget build(BuildContext context) {
    final polarity = context.polarity;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: AppRadius.full,
                gradient: LinearGradient(
                  colors: [
                    polarity.wordAccent,
                    polarity.bridgeSurface,
                    polarity.antonymAccent,
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SpectrumTick(color: polarity.wordAccent, size: 12),
                _SpectrumTick(color: colors.outline, size: 8),
                _SpectrumTick(color: polarity.onBridgeSurface, size: 10),
                _SpectrumTick(color: colors.outline, size: 8),
                _SpectrumTick(color: polarity.antonymAccent, size: 12),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Flexible(
              child: Text(
                leftWord,
                style: textTheme.labelSmall?.copyWith(color: polarity.wordAccent),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              flex: 2,
              child: Text(
                'mild · middle ground · strong',
                textAlign: TextAlign.center,
                style: textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                rightWord,
                textAlign: TextAlign.end,
                style: textTheme.labelSmall?.copyWith(color: polarity.antonymAccent),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BinaryOppositeIndicator extends StatelessWidget {
  const _BinaryOppositeIndicator({
    required this.leftWord,
    required this.rightWord,
  });

  final String leftWord;
  final String rightWord;

  @override
  Widget build(BuildContext context) {
    final polarity = context.polarity;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: polarity.wordAccent,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(AppRadius.pill),
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            borderRadius: AppRadius.full,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Text(
            'direct contrast',
            style: textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 6,
            decoration: BoxDecoration(
              color: polarity.antonymAccent,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(AppRadius.pill),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SpectrumTick extends StatelessWidget {
  const _SpectrumTick({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.surface,
          width: 1.5,
        ),
      ),
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}
