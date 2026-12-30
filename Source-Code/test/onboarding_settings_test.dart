import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:antora/providers/antora_controller.dart';
import 'package:antora/screens/onboarding_screen.dart';
import 'package:antora/screens/settings_screen.dart';
import 'package:antora/services/storage_service.dart';
import 'package:antora/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('OnboardingScreen walks through 3 steps and marks onboarding done', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();
    var completed = false;

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: OnboardingScreen(onComplete: () => completed = true),
        ),
      ),
    );

    expect(find.text('See opposites clearly'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Build natural recall'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Create a reusable library'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(controller.settings.onboardingDone, isTrue);
  });

  testWidgets('SettingsScreen updates theme, goal, accessibility, and confirms reset in 2 steps', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();
    final controller = AntoraController(storage: storage);
    await controller.load();
    await controller.toggleBookmark('daily_01');

    await tester.pumpWidget(
      AntoraScope(
        controller: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const SettingsScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.dark);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();
    expect(controller.settings.dailyGoal, 15);

    await tester.scrollUntilVisible(find.text('High Contrast'), 200);
    await tester.tap(find.text('Large Text'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High Contrast'));
    await tester.pumpAndSettle();
    expect(controller.settings.largeText, isTrue);
    expect(controller.settings.highContrast, isTrue);

    await tester.scrollUntilVisible(find.text('Reset Progress'), 200);
    await tester.tap(find.text('Reset Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Reset learning progress?'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm permanent reset'), findsOneWidget);

    await tester.tap(find.text('Reset Everything'));
    await tester.pumpAndSettle();
    expect(controller.bookmarkedPairs, isEmpty);
  });
}
