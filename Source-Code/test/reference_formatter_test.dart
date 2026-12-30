import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/models/models.dart';
import 'package:antora/providers/antora_controller.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';
import 'package:antora/utils/reference_formatter.dart';
import 'package:antora/widgets/export_reference_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const samplePair = AntonymPair(
    id: 'daily_01',
    word: 'agree',
    antonym: 'disagree',
    partOfSpeech: PartOfSpeech.verb,
    topicId: 'daily',
    difficulty: DifficultyLevel.beginner,
    simpleExplanation: 'Share the same opinion vs. differ.',
    wordExample: 'We agree on leaving early.',
    antonymExample: 'I politely disagree with that date.',
    nuanceNotes: 'Add politely to soften tone.',
    commonPrefix: 'dis-',
  );

  test('ReferenceFormatter formats single pair and list in plain text and Markdown', () {
    final plain = ReferenceFormatter.formatPair(
      samplePair,
      format: ReferenceExportFormat.plainText,
      topicName: 'Daily Conversation',
      personalNote: 'Use in meetings.',
    );
    expect(plain, contains('Agree ↔ Disagree'));
    expect(plain, contains('Meaning: Share the same opinion vs. differ.'));
    expect(plain, contains('My note: Use in meetings.'));

    final mdList = ReferenceFormatter.formatList(
      const [samplePair],
      format: ReferenceExportFormat.markdown,
      title: 'My Reference',
      topicNameResolver: (_) => 'Daily Conversation',
      personalNoteResolver: (_) => 'Use in meetings.',
    );
    expect(mdList, contains('# My Reference'));
    expect(mdList, contains('### Agree ↔ Disagree'));
    expect(mdList, contains('Prefix `dis-`'));
    expect(mdList, contains('**My note:** Use in meetings.'));
  });

  testWidgets('ExportReferenceSheet switches formats and copies to clipboard', (tester) async {
    String? copiedText;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final args = call.arguments as Map<dynamic, dynamic>;
        copiedText = args['text'] as String?;
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () => ExportReferenceSheet.show(
                    context,
                    title: 'Saved Pairs',
                    pairs: const [samplePair],
                  ),
                  child: const Text('Open Export'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Export'));
    await tester.pumpAndSettle();
    expect(find.text('Export Reference List'), findsOneWidget);

    await tester.tap(find.text('Markdown'));
    await tester.pumpAndSettle();
    expect(find.text('Copy as Markdown'), findsOneWidget);

    await tester.tap(find.text('Copy as Markdown'));
    await tester.pumpAndSettle();

    expect(copiedText, contains('# Saved Pairs'));
    expect(copiedText, contains('### Agree ↔ Disagree'));
    expect(find.text('Copied 1 pair as Markdown.'), findsOneWidget);
  });
}
