import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:antora/models/models.dart';
import 'package:antora/theme/app_theme.dart';
import 'package:antora/widgets/antonym_visualizer.dart';

void main() {
  Widget wrap(Widget child, {ThemeData? theme}) {
    return MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(body: Padding(padding: AppSpacing.cardPadding, child: child)),
    );
  }

  testWidgets('renders gradable spectrum bar, badges, and nuance note', (tester) async {
    const pair = AntonymPair(
      id: 'emotions_09',
      word: 'warm',
      antonym: 'cold',
      partOfSpeech: PartOfSpeech.adjective,
      topicId: 'emotions',
      difficulty: DifficultyLevel.beginner,
      simpleExplanation: 'Friendly in tone vs. distant.',
      wordExample: 'She offered a warm smile.',
      antonymExample: 'His cold response felt awkward.',
      nuanceNotes: 'Cool and lukewarm sit between warm and cold.',
      isGradable: true,
    );

    await tester.pumpWidget(wrap(const AntonymVisualizer(pair: pair)));

    expect(find.text('Warm'), findsOneWidget);
    expect(find.text('Cold'), findsOneWidget);
    expect(find.text('Adjective'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text('Gradable scale'), findsOneWidget);
    expect(find.text('mild · middle ground · strong'), findsOneWidget);
    expect(find.text('Cool and lukewarm sit between warm and cold.'), findsOneWidget);
  });

  testWidgets('renders direct contrast indicator and prefix badge for non-gradable pair', (tester) async {
    const pair = AntonymPair(
      id: 'daily_01',
      word: 'agree',
      antonym: 'disagree',
      partOfSpeech: PartOfSpeech.verb,
      topicId: 'daily',
      difficulty: DifficultyLevel.beginner,
      simpleExplanation: 'Share an opinion vs. differ.',
      wordExample: 'We agree on the plan.',
      antonymExample: 'I politely disagree.',
      commonPrefix: 'dis-',
      isGradable: false,
    );

    await tester.pumpWidget(wrap(const AntonymVisualizer(pair: pair), theme: AppTheme.dark));

    expect(find.text('Agree'), findsOneWidget);
    expect(find.text('Disagree'), findsOneWidget);
    expect(find.text('Direct opposite'), findsOneWidget);
    expect(find.text('direct contrast'), findsOneWidget);
    expect(find.text('Prefix dis-'), findsOneWidget);
  });

  testWidgets('compact mode hides metadata badges and spectrum bar', (tester) async {
    const pair = AntonymPair(
      id: 'work_02',
      word: 'expand',
      antonym: 'shrink',
      partOfSpeech: PartOfSpeech.verb,
      topicId: 'workplace',
      difficulty: DifficultyLevel.beginner,
      simpleExplanation: 'Grow larger vs. become smaller.',
      wordExample: 'Expand your notes.',
      antonymExample: 'Sweaters shrink.',
      isGradable: true,
    );

    await tester.pumpWidget(wrap(const AntonymVisualizer(pair: pair, compact: true)));

    expect(find.text('Expand'), findsOneWidget);
    expect(find.text('Shrink'), findsOneWidget);
    expect(find.text('Gradable scale'), findsNothing);
    expect(find.text('mild · middle ground · strong'), findsNothing);
  });
}
