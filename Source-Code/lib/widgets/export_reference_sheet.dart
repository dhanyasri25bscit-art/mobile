import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../providers/antora_controller.dart';
import '../theme/app_theme.dart';
import '../utils/reference_formatter.dart';

/// Preview and clipboard copy sheet for exporting a single pair or a filtered
/// topic/reference list as plain text or Markdown.
class ExportReferenceSheet extends StatefulWidget {
  const ExportReferenceSheet({
    super.key,
    required this.title,
    required this.pairs,
    this.isSinglePair = false,
  });

  final String title;
  final List<AntonymPair> pairs;
  final bool isSinglePair;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required List<AntonymPair> pairs,
    bool isSinglePair = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ExportReferenceSheet(
        title: title,
        pairs: pairs,
        isSinglePair: isSinglePair,
      ),
    );
  }

  @override
  State<ExportReferenceSheet> createState() => _ExportReferenceSheetState();
}

class _ExportReferenceSheetState extends State<ExportReferenceSheet> {
  ReferenceExportFormat _format = ReferenceExportFormat.plainText;

  String _buildOutput(AntoraController controller) {
    if (widget.isSinglePair && widget.pairs.isNotEmpty) {
      final pair = widget.pairs.first;
      return ReferenceFormatter.formatPair(
        pair,
        format: _format,
        topicName: controller.topicById(pair.topicId)?.name,
        personalNote: controller.progressFor(pair.id).personalNote,
      );
    }

    return ReferenceFormatter.formatList(
      widget.pairs,
      format: _format,
      title: widget.title,
      topicNameResolver: (topicId) => controller.topicById(topicId)?.name ?? '',
      personalNoteResolver: (pairId) => controller.progressFor(pairId).personalNote,
    );
  }

  Future<void> _copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          widget.isSinglePair
              ? 'Copied pair as ${_format.label}.'
              : 'Copied ${widget.pairs.length} pair${widget.pairs.length == 1 ? '' : 's'} as ${_format.label}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AntoraScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final preview = _buildOutput(controller);

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (context, scrollController) => Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isSinglePair ? 'Copy Antonym Pair' : 'Export Reference List',
                style: textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.isSinglePair
                    ? widget.title
                    : '${widget.title} · ${widget.pairs.length} pair${widget.pairs.length == 1 ? '' : 's'}',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ReferenceExportFormat>(
                  showSelectedIcon: false,
                  segments: [
                    for (final format in ReferenceExportFormat.values)
                      ButtonSegment(value: format, label: Text(format.label)),
                  ],
                  selected: {_format},
                  onSelectionChanged: (selection) {
                    setState(() => _format = selection.first);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: Container(
                  padding: AppSpacing.compactCardPadding,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: AppRadius.cardMd,
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: SelectableText(
                      preview,
                      style: textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: colors.onSurface,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: widget.pairs.isEmpty
                    ? null
                    : () => _copyToClipboard(preview),
                icon: const Icon(Icons.copy_rounded),
                label: Text('Copy as ${_format.label}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
