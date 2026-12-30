import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/pair_detail_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PairDetailScreen steps through understand, context, quick check, and saves state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();
    final pair = controller.allPairs.first;

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: PairDetailScreen(pair: pair),
        ),
      ),
    );

    // Step 1: Visualize & Understand
    expect(find.text('STEP 1 · VISUALIZE & UNDERSTAND'), findsOneWidget);
    expect(find.text(pair.simpleExplanation), findsOneWidget);

    // Bookmark toggle
    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pump();
    expect(controller.progressFor(pair.id).isBookmarked, isTrue);

    // Step 2: Everyday Situations
    await tester.tap(find.text('Next Step'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 2 · EVERYDAY SITUATIONS'), findsOneWidget);
    expect(find.text('“${pair.wordExample}”'), findsOneWidget);
    expect(find.text('“${pair.antonymExample}”'), findsOneWidget);

    // Step 3: Quick Check
    await tester.tap(find.text('Next Step'));
    await tester.pumpAndSettle();
    expect(find.text('STEP 3 · QUICK CHECK'), findsOneWidget);

    await tester.tap(find.text(pair.antonym));
    await tester.pumpAndSettle();
    expect(find.text('Nice work! Progress updated.'), findsOneWidget);
    expect(controller.progressFor(pair.id).timesCorrect, 1);

    // Personal Note & Mastery selector
    await tester.scrollUntilVisible(find.text('Save note'), 200);
    await tester.enterText(find.byType(TextField), 'Helpful everyday reminder.');
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();
    expect(controller.progressFor(pair.id).personalNote, 'Helpful everyday reminder.');
  });
}
