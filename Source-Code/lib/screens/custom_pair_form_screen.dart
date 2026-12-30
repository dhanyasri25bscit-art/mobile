import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';

class CustomPairFormScreen extends StatefulWidget {
  const CustomPairFormScreen({
    super.key,
    this.existingPair,
    this.initialTopicId,
  });

  final AntonymPair? existingPair;
  final String? initialTopicId;

  static Future<void> show(
    BuildContext context, {
    AntonymPair? existingPair,
    String? initialTopicId,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomPairFormScreen(
          existingPair: existingPair,
          initialTopicId: initialTopicId,
        ),
      ),
    );
  }

  @override
  State<CustomPairFormScreen> createState() => _CustomPairFormScreenState();
}

class _CustomPairFormScreenState extends State<CustomPairFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _wordController;
  late final TextEditingController _antonymController;
  late final TextEditingController _explanationController;
  late final TextEditingController _wordExampleController;
  late final TextEditingController _antonymExampleController;
  late final TextEditingController _nuanceController;
  late final TextEditingController _prefixController;
  late final TextEditingController _personalNoteController;

  late String _topicId;
  late PartOfSpeech _partOfSpeech;
  late DifficultyLevel _difficulty;
  late bool _isGradable;
  bool _initialized = false;
  bool _saving = false;

  bool get _isEditing => widget.existingPair != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPair;
    _wordController = TextEditingController(text: existing?.word ?? '');
    _antonymController = TextEditingController(text: existing?.antonym ?? '');
    _explanationController =
        TextEditingController(text: existing?.simpleExplanation ?? '');
    _wordExampleController =
        TextEditingController(text: existing?.wordExample ?? '');
    _antonymExampleController =
        TextEditingController(text: existing?.antonymExample ?? '');
    _nuanceController = TextEditingController(text: existing?.nuanceNotes ?? '');
    _prefixController = TextEditingController(text: existing?.commonPrefix ?? '');
    _personalNoteController = TextEditingController();

    _partOfSpeech = existing?.partOfSpeech ?? PartOfSpeech.adjective;
    _difficulty = existing?.difficulty ?? DifficultyLevel.beginner;
    _isGradable = existing?.isGradable ?? false;
    _topicId = existing?.topicId ?? widget.initialTopicId ?? 'daily';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final controller = AntoraScope.of(context);
      if (_isEditing) {
        _personalNoteController.text =
            controller.progressFor(widget.existingPair!.id).personalNote;
      }
      if (controller.topicById(_topicId) == null && controller.topics.isNotEmpty) {
        _topicId = controller.topics.first.id;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _wordController.dispose();
    _antonymController.dispose();
    _explanationController.dispose();
    _wordExampleController.dispose();
    _antonymExampleController.dispose();
    _nuanceController.dispose();
    _prefixController.dispose();
    _personalNoteController.dispose();
    super.dispose();
  }

  Future<void> _save(AntoraController controller) async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);

    final prefix = _prefixController.text.trim();
    final pair = AntonymPair(
      id: widget.existingPair?.id ?? '',
      word: _wordController.text.trim(),
      antonym: _antonymController.text.trim(),
      partOfSpeech: _partOfSpeech,
      topicId: _topicId,
      difficulty: _difficulty,
      simpleExplanation: _explanationController.text.trim(),
      wordExample: _wordExampleController.text.trim(),
      antonymExample: _antonymExampleController.text.trim(),
      nuanceNotes: _nuanceController.text.trim(),
      isGradable: _isGradable,
      commonPrefix: prefix.isEmpty ? null : prefix,
      isCustom: true,
    );

    final String savedId;
    if (_isEditing) {
      await controller.updateCustomPair(pair);
      savedId = pair.id;
    } else {
      final created = await controller.addCustomPair(pair);
      savedId = created.id;
    }

    final note = _personalNoteController.text.trim();
    if (note.isNotEmpty || _isEditing) {
      await controller.savePersonalNote(savedId, note);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Updated “${pair.word} ↔ ${pair.antonym}”.'
              : 'Added “${pair.word} ↔ ${pair.antonym}” to your Reference.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete(AntoraController controller) async {
    final existing = widget.existingPair;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete custom pair?'),
        content: Text(
          'This will remove “${existing.word} ↔ ${existing.antonym}” from your Reference, Search, and Practice topics.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await controller.deleteCustomPair(existing.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Custom Pair' : 'Add Custom Pair'),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: () => _confirmDelete(controller),
              tooltip: 'Delete custom pair',
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Text(
              'Custom pairs automatically appear in Search, Topic Detail, Reference, and Practice modes.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),

            // ── Word & Antonym ──────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _wordController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Word *',
                      hintText: 'e.g., crisp',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a word';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextFormField(
                    controller: _antonymController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Antonym *',
                      hintText: 'e.g., soggy',
                    ),
                    validator: (value) {
                      final antonym = value?.trim() ?? '';
                      if (antonym.isEmpty) return 'Enter an opposite';
                      if (antonym.toLowerCase() ==
                          _wordController.text.trim().toLowerCase()) {
                        return 'Must differ from word';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Topic & Part of Speech ──────────────────────────────────────
            DropdownButtonFormField<String>(
              initialValue: _topicId,
              decoration: const InputDecoration(labelText: 'Topic'),
              items: [
                for (final topic in controller.topics)
                  DropdownMenuItem(value: topic.id, child: Text(topic.name)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _topicId = value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<PartOfSpeech>(
              initialValue: _partOfSpeech,
              decoration: const InputDecoration(labelText: 'Part of Speech'),
              items: [
                for (final pos in PartOfSpeech.values)
                  DropdownMenuItem(value: pos, child: Text(pos.label)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _partOfSpeech = value);
              },
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Difficulty ──────────────────────────────────────────────────
            Text('Difficulty', style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<DifficultyLevel>(
                showSelectedIcon: false,
                segments: [
                  for (final level in DifficultyLevel.values)
                    ButtonSegment(value: level, label: Text(level.label)),
                ],
                selected: {_difficulty},
                onSelectionChanged: (selection) {
                  setState(() => _difficulty = selection.first);
                },
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // ── Simple Explanation ──────────────────────────────────────────
            TextFormField(
              controller: _explanationController,
              maxLines: 3,
              minLines: 2,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Simple Explanation *',
                hintText: 'Explain the contrast in plain, everyday language.',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Add a short explanation';
                }
                return null;
              },
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Optional Examples & Notes ───────────────────────────────────
            TextFormField(
              controller: _wordExampleController,
              maxLines: 2,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: 'Example for word (optional)',
                hintText: 'Toast the bread until crisp.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _antonymExampleController,
              maxLines: 2,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: 'Example for antonym (optional)',
                hintText: 'The fries turned soggy in the box.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _nuanceController,
              decoration: const InputDecoration(
                labelText: 'Nuance note (optional)',
                hintText: 'Any middle-ground word or usage tip',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _prefixController,
              decoration: const InputDecoration(
                labelText: 'Negative prefix (optional)',
                hintText: 'e.g., un-, in-, dis-',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _personalNoteController,
              maxLines: 2,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: 'Personal note (optional)',
                hintText: 'Add a quick reminder for yourself',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Gradable scale opposite'),
              subtitle: const Text('Check this if there is a middle ground between both words.'),
              value: _isGradable,
              onChanged: (value) => setState(() => _isGradable = value),
            ),

            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : () => _save(controller),
                icon: Icon(_isEditing ? Icons.save_outlined : Icons.add_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Add Custom Pair'),
              ),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
