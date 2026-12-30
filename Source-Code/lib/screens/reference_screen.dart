import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/antonym_visualizer.dart';
import '../widgets/export_reference_sheet.dart';
import 'custom_pair_form_screen.dart';
import 'pair_detail_screen.dart';

enum _ReferenceTab {
  saved('Saved'),
  custom('Custom'),
  notes('Notes');

  const _ReferenceTab(this.label);

  final String label;
}

class ReferenceScreen extends StatefulWidget {
  const ReferenceScreen({
    super.key,
    this.onAddCustomPair,
    this.onEditCustomPair,
    this.onExportReference,
  });

  final VoidCallback? onAddCustomPair;
  final ValueChanged<AntonymPair>? onEditCustomPair;
  final ValueChanged<List<AntonymPair>>? onExportReference;

  @override
  State<ReferenceScreen> createState() => _ReferenceScreenState();
}

class _ReferenceScreenState extends State<ReferenceScreen> {
  _ReferenceTab _activeTab = _ReferenceTab.saved;
  String? _topicFilterId;
  MasteryLevel? _masteryFilter;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AntonymPair> _basePairs(AntoraController controller) {
    return switch (_activeTab) {
      _ReferenceTab.saved => controller.bookmarkedPairs,
      _ReferenceTab.custom => controller.customPairs,
      _ReferenceTab.notes => controller.notedPairs,
    };
  }

  List<AntonymPair> _filteredPairs(AntoraController controller) {
    final query = _searchController.text.trim().toLowerCase();
    return _basePairs(controller).where((pair) {
      final progress = controller.progressFor(pair.id);
      if (_topicFilterId != null && pair.topicId != _topicFilterId) {
        return false;
      }
      if (_masteryFilter != null && progress.masteryLevel != _masteryFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return pair.word.toLowerCase().contains(query) ||
          pair.antonym.toLowerCase().contains(query) ||
          pair.simpleExplanation.toLowerCase().contains(query) ||
          progress.personalNote.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final savedCount = controller.bookmarkedPairs.length;
    final customCount = controller.customPairs.length;
    final notedCount = controller.notedPairs.length;
    final filtered = _filteredPairs(controller);
    final hasFilter = _topicFilterId != null ||
        _masteryFilter != null ||
        _searchController.text.trim().isNotEmpty;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.responsivePadding(context),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Reference', style: textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Your reusable personal antonym library',
                      style: textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              if (filtered.isNotEmpty)
                IconButton(
                  onPressed: () {
                    if (widget.onExportReference != null) {
                      widget.onExportReference!(filtered);
                    } else {
                      final title = switch (_activeTab) {
                        _ReferenceTab.saved => 'Saved Antonym Pairs',
                        _ReferenceTab.custom => 'My Custom Antonym Pairs',
                        _ReferenceTab.notes => 'Annotated Antonym Pairs',
                      };
                      ExportReferenceSheet.show(
                        context,
                        title: title,
                        pairs: filtered,
                      );
                    }
                  },
                  tooltip: 'Copy or export reference list',
                  icon: const Icon(Icons.ios_share_rounded),
                ),
              IconButton.filledTonal(
                onPressed: widget.onAddCustomPair ??
                    () => CustomPairFormScreen.show(context),
                tooltip: 'Add custom pair',
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.lg),

          // ── Segmented Tabs ────────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<_ReferenceTab>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: _ReferenceTab.saved,
                  label: Text('Saved ($savedCount)'),
                ),
                ButtonSegment(
                  value: _ReferenceTab.custom,
                  label: Text('Custom ($customCount)'),
                ),
                ButtonSegment(
                  value: _ReferenceTab.notes,
                  label: Text('Notes ($notedCount)'),
                ),
              ],
              selected: {_activeTab},
              onSelectionChanged: (selection) {
                setState(() => _activeTab = selection.first);
              },
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // ── Quick Search ──────────────────────────────────────────────────
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Filter your reference pairs…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () => setState(() => _searchController.clear()),
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                    ),
              isDense: true,
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // ── Mastery & Topic Filter Chips ──────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final level in MasteryLevel.values) ...[
                  FilterChip(
                    label: Text(level.label),
                    selected: _masteryFilter == level,
                    onSelected: (selected) {
                      setState(() => _masteryFilter = selected ? level : null);
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                for (final topic in controller.topics) ...[
                  ChoiceChip(
                    label: Text(topic.name),
                    selected: _topicFilterId == topic.id,
                    onSelected: (selected) {
                      setState(() => _topicFilterId = selected ? topic.id : null);
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          Row(
            children: [
              Expanded(
                child: Text(
                  '${filtered.length} entr${filtered.length == 1 ? 'y' : 'ies'}',
                  style: textTheme.titleSmall,
                ),
              ),
              if (hasFilter)
                TextButton(
                  onPressed: () => setState(() {
                    _searchController.clear();
                    _topicFilterId = null;
                    _masteryFilter = null;
                  }),
                  child: const Text('Clear filters'),
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          // ── Reference List or Empty State ─────────────────────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: filtered.isEmpty
                ? Card(
                    key: ValueKey('empty_${_activeTab.name}_$hasFilter'),
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        children: [
                          Icon(
                            _emptyIcon(_activeTab),
                            size: 40,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _emptyTitle(_activeTab, hasFilter),
                            style: textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            _emptySubtitle(_activeTab, hasFilter),
                            style: textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          if (_activeTab == _ReferenceTab.custom) ...[
                            const SizedBox(height: AppSpacing.md),
                            FilledButton.icon(
                              onPressed: widget.onAddCustomPair ??
                                  () => CustomPairFormScreen.show(context),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Add custom pair'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                : Column(
                    key: ValueKey('list_${_activeTab.name}_${filtered.length}'),
                    children: [
                      for (final pair in filtered) ...[
                        _ReferencePairCard(
                          pair: pair,
                          topicName: controller.topicById(pair.topicId)?.name ??
                              'Everyday',
                          progress: controller.progressFor(pair.id),
                          onTap: () => PairDetailScreen.show(context, pair),
                          onToggleBookmark: () =>
                              controller.toggleBookmark(pair.id),
                          onEdit: pair.isCustom
                              ? () {
                                  if (widget.onEditCustomPair != null) {
                                    widget.onEditCustomPair!(pair);
                                  } else {
                                    CustomPairFormScreen.show(
                                      context,
                                      existingPair: pair,
                                    );
                                  }
                                }
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
          ),

          if (filtered.isNotEmpty && widget.onAddCustomPair == null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Tip: Tap any pair to update its mastery level, bookmark status, or personal note.',
                style: textTheme.bodySmall?.copyWith(color: polarity.onBridgeSurface),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }

  IconData _emptyIcon(_ReferenceTab tab) {
    return switch (tab) {
      _ReferenceTab.saved => Icons.bookmark_border_rounded,
      _ReferenceTab.custom => Icons.edit_note_rounded,
      _ReferenceTab.notes => Icons.sticky_note_2_outlined,
    };
  }

  String _emptyTitle(_ReferenceTab tab, bool hasFilter) {
    if (hasFilter) return 'No matching reference entries';
    return switch (tab) {
      _ReferenceTab.saved => 'No saved pairs yet',
      _ReferenceTab.custom => 'No custom pairs yet',
      _ReferenceTab.notes => 'No personal notes yet',
    };
  }

  String _emptySubtitle(_ReferenceTab tab, bool hasFilter) {
    if (hasFilter) {
      return 'Try clearing your search text or removing topic and mastery filters.';
    }
    return switch (tab) {
      _ReferenceTab.saved =>
        'Tap the bookmark icon on any antonym pair to build a quick personal reference.',
      _ReferenceTab.custom =>
        'Add your own word pairs for everyday reading, writing, or workplace terms.',
      _ReferenceTab.notes =>
        'Open any pair and write a personal memory cue or example sentence.',
    };
  }
}

class _ReferencePairCard extends StatelessWidget {
  const _ReferencePairCard({
    required this.pair,
    required this.topicName,
    required this.progress,
    required this.onTap,
    required this.onToggleBookmark,
    this.onEdit,
  });

  final AntonymPair pair;
  final String topicName;
  final UserPairProgress progress;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.compactCardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.xs + 2,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(topicName, style: textTheme.labelSmall),
                        Text('· ${progress.masteryLevel.label}', style: textTheme.labelSmall),
                        if (pair.isCustom)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs + 2,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: polarity.masteredContainer,
                              borderRadius: AppRadius.full,
                            ),
                            child: Text(
                              'Custom',
                              style: textTheme.labelSmall?.copyWith(
                                color: polarity.onMasteredContainer,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      onPressed: onEdit,
                      constraints: const BoxConstraints(
                        minWidth: AppSpacing.minTouchTarget,
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      tooltip: 'Edit custom pair',
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                  IconButton(
                    onPressed: onToggleBookmark,
                    constraints: const BoxConstraints(
                      minWidth: AppSpacing.minTouchTarget,
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    tooltip: progress.isBookmarked
                        ? 'Remove bookmark'
                        : 'Save pair',
                    icon: Icon(
                      progress.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: progress.isBookmarked
                          ? polarity.antonymAccent
                          : colors.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AntonymVisualizer(pair: pair, compact: true),
              const SizedBox(height: AppSpacing.sm),
              Text(pair.simpleExplanation, style: textTheme.bodySmall),
              if (progress.personalNote.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.sm + 2),
                  decoration: BoxDecoration(
                    color: polarity.learningContainer,
                    borderRadius: AppRadius.cardSm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 16,
                        color: polarity.learning,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          progress.personalNote,
                          style: textTheme.bodySmall?.copyWith(
                            color: polarity.onLearningContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
