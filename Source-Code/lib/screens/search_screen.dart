import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import 'custom_pair_form_screen.dart';
import 'pair_detail_screen.dart';

/// Fast global search and multi-filter screen across words, antonyms,
/// simple explanations, everyday examples, nuance notes, and personal notes.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  static Future<void> show(BuildContext context, {String initialQuery = ''}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SearchScreen(initialQuery: initialQuery),
      ),
    );
  }

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const List<String> _suggestions = [
    'polite',
    'expand',
    'calm',
    'budget',
    'travel',
    'dis-',
    'un-',
  ];

  late final TextEditingController _queryController;
  String? _selectedTopicId;
  DifficultyLevel? _selectedDifficulty;
  PartOfSpeech? _selectedPos;
  bool _bookmarkedOnly = false;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _selectedTopicId != null ||
      _selectedDifficulty != null ||
      _selectedPos != null ||
      _bookmarkedOnly;

  void _clearAll() {
    setState(() {
      _queryController.clear();
      _selectedTopicId = null;
      _selectedDifficulty = null;
      _selectedPos = null;
      _bookmarkedOnly = false;
    });
  }

  List<AntonymPair> _filterPairs(AntoraController controller) {
    final query = _queryController.text.trim().toLowerCase();

    return controller.allPairs.where((pair) {
      final progress = controller.progressFor(pair.id);

      if (_selectedTopicId != null && pair.topicId != _selectedTopicId) {
        return false;
      }
      if (_selectedDifficulty != null && pair.difficulty != _selectedDifficulty) {
        return false;
      }
      if (_selectedPos != null && pair.partOfSpeech != _selectedPos) {
        return false;
      }
      if (_bookmarkedOnly && !progress.isBookmarked) {
        return false;
      }
      if (query.isEmpty) return true;

      return pair.word.toLowerCase().contains(query) ||
          pair.antonym.toLowerCase().contains(query) ||
          pair.simpleExplanation.toLowerCase().contains(query) ||
          pair.wordExample.toLowerCase().contains(query) ||
          pair.antonymExample.toLowerCase().contains(query) ||
          pair.nuanceNotes.toLowerCase().contains(query) ||
          (pair.commonPrefix?.toLowerCase().contains(query) ?? false) ||
          progress.personalNote.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;

    final results = _filterPairs(controller);
    final query = _queryController.text.trim();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.md),
          child: TextField(
            controller: _queryController,
            autofocus: widget.initialQuery.isEmpty,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search words, opposites, examples, notes…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () => setState(() => _queryController.clear()),
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                    ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: AppSpacing.responsivePadding(context).copyWith(top: AppSpacing.sm),
        children: [
          // ── Bookmark & Quick Filter Row ───────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                FilterChip(
                  avatar: Icon(
                    _bookmarkedOnly ? Icons.bookmark : Icons.bookmark_border,
                    size: 16,
                    color: _bookmarkedOnly
                        ? polarity.antonymAccent
                        : colors.onSurfaceVariant,
                  ),
                  label: const Text('Bookmarked'),
                  selected: _bookmarkedOnly,
                  onSelected: (value) => setState(() => _bookmarkedOnly = value),
                ),
                const SizedBox(width: AppSpacing.sm),
                for (final diff in DifficultyLevel.values) ...[
                  FilterChip(
                    label: Text(diff.label),
                    selected: _selectedDifficulty == diff,
                    onSelected: (selected) {
                      setState(() => _selectedDifficulty = selected ? diff : null);
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                for (final pos in PartOfSpeech.values) ...[
                  FilterChip(
                    label: Text(pos.label),
                    selected: _selectedPos == pos,
                    onSelected: (selected) {
                      setState(() => _selectedPos = selected ? pos : null);
                    },
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // ── Topic Filter Chips ────────────────────────────────────────────
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.topics.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ChoiceChip(
                    label: const Text('All topics'),
                    selected: _selectedTopicId == null,
                    onSelected: (_) => setState(() => _selectedTopicId = null),
                  );
                }
                final topic = controller.topics[index - 1];
                return ChoiceChip(
                  label: Text(topic.name),
                  selected: _selectedTopicId == topic.id,
                  onSelected: (selected) {
                    setState(() => _selectedTopicId = selected ? topic.id : null);
                  },
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // ── Suggestions when no query/filter is active ────────────────────
          if (query.isEmpty && !_hasActiveFilters) ...[
            Text('Try searching for', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs + 2),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final suggestion in _suggestions)
                  ActionChip(
                    label: Text(suggestion),
                    onPressed: () {
                      setState(() {
                        _queryController.text = suggestion;
                        _queryController.selection = TextSelection.fromPosition(
                          TextPosition(offset: suggestion.length),
                        );
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // ── Result Count & Clear Button ───────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Text(
                  '${results.length} pair${results.length == 1 ? '' : 's'} found',
                  style: textTheme.titleSmall,
                ),
              ),
              if (query.isNotEmpty || _hasActiveFilters)
                TextButton(
                  onPressed: _clearAll,
                  child: const Text('Clear filters'),
                ),
            ],
          ),

          const SizedBox(height: AppSpacing.xs),

          // ── Empty State or Results ────────────────────────────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: results.isEmpty
                ? Card(
                    key: const ValueKey('search_empty'),
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 40,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'No matching antonym pairs',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Try a broader keyword, remove a filter, or tap one of the suggestions below.',
                            style: textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              for (final suggestion in _suggestions.take(4))
                                ActionChip(
                                  label: Text(suggestion),
                                  onPressed: () {
                                    setState(() {
                                      _selectedTopicId = null;
                                      _selectedDifficulty = null;
                                      _selectedPos = null;
                                      _bookmarkedOnly = false;
                                      _queryController.text = suggestion;
                                    });
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          FilledButton.tonalIcon(
                            onPressed: () => CustomPairFormScreen.show(
                              context,
                              initialTopicId: _selectedTopicId,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add custom pair'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    key: ValueKey('search_results_${results.length}'),
                    children: [
                      for (final pair in results) ...[
                        _SearchResultCard(
                          pair: pair,
                          topicName: controller.topicById(pair.topicId)?.name ??
                              'Everyday',
                          progress: controller.progressFor(pair.id),
                          onTap: () => PairDetailScreen.show(context, pair),
                          onToggleBookmark: () =>
                              controller.toggleBookmark(pair.id),
                        ),
                        const SizedBox(height: AppSpacing.sm + 2),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.pair,
    required this.topicName,
    required this.progress,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final AntonymPair pair;
  final String topicName;
  final UserPairProgress progress;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final polarity = context.polarity;
    final hasNote = progress.personalNote.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        Text(
                          _capitalize(pair.word),
                          style: textTheme.titleMedium?.copyWith(color: polarity.wordAccent),
                        ),
                        Icon(
                          Icons.swap_horiz_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        Text(
                          _capitalize(pair.antonym),
                          style: textTheme.titleMedium?.copyWith(color: polarity.antonymAccent),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      pair.simpleExplanation,
                      style: textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (hasNote) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.sticky_note_2_outlined,
                            size: 13,
                            color: polarity.learning,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              progress.personalNote,
                              style: textTheme.labelSmall?.copyWith(
                                color: polarity.onLearningContainer,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs + 2),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        Text(topicName, style: textTheme.labelSmall),
                        Text('· ${pair.partOfSpeech.label}', style: textTheme.labelSmall),
                        Text('· ${pair.difficulty.label}', style: textTheme.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onToggleBookmark,
                tooltip: progress.isBookmarked ? 'Remove bookmark' : 'Save pair',
                icon: Icon(
                  progress.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: progress.isBookmarked
                      ? polarity.antonymAccent
                      : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}
