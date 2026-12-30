import '../models/models.dart';

enum ReferenceExportFormat {
  plainText('Plain Text'),
  markdown('Markdown');

  const ReferenceExportFormat(this.label);

  final String label;
}

/// Formats single antonym pairs or filtered reference/topic lists into clean,
/// copy-ready plain text or Markdown.
abstract final class ReferenceFormatter {
  static String formatPair(
    AntonymPair pair, {
    required ReferenceExportFormat format,
    String? topicName,
    String personalNote = '',
  }) {
    final buffer = StringBuffer();
    final note = personalNote.trim();
    final prefix = pair.commonPrefix?.trim() ?? '';

    switch (format) {
      case ReferenceExportFormat.plainText:
        buffer.write('${_capitalize(pair.word)} ↔ ${_capitalize(pair.antonym)}');
        buffer.write(' (${pair.partOfSpeech.label}, ${pair.difficulty.label}');
        if (topicName != null && topicName.trim().isNotEmpty) {
          buffer.write(' · $topicName');
        }
        buffer.writeln(')');
        buffer.writeln('Meaning: ${pair.simpleExplanation}');
        if (pair.wordExample.trim().isNotEmpty) {
          buffer.writeln('• ${_capitalize(pair.word)}: ${pair.wordExample}');
        }
        if (pair.antonymExample.trim().isNotEmpty) {
          buffer.writeln('• ${_capitalize(pair.antonym)}: ${pair.antonymExample}');
        }
        if (pair.nuanceNotes.trim().isNotEmpty) {
          buffer.writeln('Nuance: ${pair.nuanceNotes}');
        }
        if (prefix.isNotEmpty) {
          buffer.writeln('Prefix: $prefix');
        }
        if (note.isNotEmpty) {
          buffer.writeln('My note: $note');
        }

      case ReferenceExportFormat.markdown:
        buffer.write('### ${_capitalize(pair.word)} ↔ ${_capitalize(pair.antonym)}');
        buffer.writeln();
        final meta = <String>[
          pair.partOfSpeech.label,
          pair.difficulty.label,
          if (topicName != null && topicName.trim().isNotEmpty) topicName,
          if (pair.isGradable) 'Gradable',
          if (prefix.isNotEmpty) 'Prefix `$prefix`',
        ];
        buffer.writeln('*${meta.join(' · ')}*');
        buffer.writeln();
        buffer.writeln('- **Meaning:** ${pair.simpleExplanation}');
        if (pair.wordExample.trim().isNotEmpty) {
          buffer.writeln('- **${_capitalize(pair.word)}:** ${pair.wordExample}');
        }
        if (pair.antonymExample.trim().isNotEmpty) {
          buffer.writeln('- **${_capitalize(pair.antonym)}:** ${pair.antonymExample}');
        }
        if (pair.nuanceNotes.trim().isNotEmpty) {
          buffer.writeln('- **Nuance:** ${pair.nuanceNotes}');
        }
        if (note.isNotEmpty) {
          buffer.writeln('- **My note:** $note');
        }
    }

    return buffer.toString().trimRight();
  }

  static String formatList(
    List<AntonymPair> pairs, {
    required ReferenceExportFormat format,
    required String title,
    String Function(String topicId)? topicNameResolver,
    String Function(String pairId)? personalNoteResolver,
  }) {
    if (pairs.isEmpty) {
      return format == ReferenceExportFormat.markdown
          ? '# $title\n\n_No antonym pairs in this list._'
          : '$title\n\nNo antonym pairs in this list.';
    }

    final buffer = StringBuffer();
    switch (format) {
      case ReferenceExportFormat.plainText:
        buffer.writeln('$title (${pairs.length} pairs)');
        buffer.writeln('=' * 32);
        for (var i = 0; i < pairs.length; i++) {
          final pair = pairs[i];
          if (i > 0) buffer.writeln();
          buffer.writeln(
            formatPair(
              pair,
              format: format,
              topicName: topicNameResolver?.call(pair.topicId),
              personalNote: personalNoteResolver?.call(pair.id) ?? '',
            ),
          );
        }

      case ReferenceExportFormat.markdown:
        buffer.writeln('# $title');
        buffer.writeln();
        buffer.writeln('${pairs.length} antonym pair${pairs.length == 1 ? '' : 's'} · Exported from Antora');
        for (final pair in pairs) {
          buffer.writeln();
          buffer.writeln(
            formatPair(
              pair,
              format: format,
              topicName: topicNameResolver?.call(pair.topicId),
              personalNote: personalNoteResolver?.call(pair.id) ?? '',
            ),
          );
        }
    }

    return buffer.toString().trimRight();
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}
