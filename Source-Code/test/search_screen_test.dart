import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/search_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('SearchScreen filters across words, personal notes, and chips', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();

    await controller.savePersonalNote('daily_01', 'Use in polite status meetings');
    await controller.toggleBookmark('daily_01');

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const SearchScreen(),
        ),
      ),
    );

    // Search by personal note
    await tester.enterText(find.byType(TextField), 'status meetings');
    await tester.pumpAndSettle();
    expect(find.text('1 pair found'), findsOneWidget);
    expect(find.text('Agree'), findsOneWidget);

    // Empty state on nonsense query
    await tester.enterText(find.byType(TextField), 'zzzznonexistent');
    await tester.pumpAndSettle();
    expect(find.text('No matching antonym pairs'), findsOneWidget);

    // Clear filters and apply Bookmarked chip
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bookmarked'));
    await tester.pumpAndSettle();
    expect(find.text('1 pair found'), findsOneWidget);
    expect(find.text('Agree'), findsOneWidget);
  });
}
