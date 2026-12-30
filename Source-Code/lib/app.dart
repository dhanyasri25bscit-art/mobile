import 'package:material_ui/material_ui.dart';

import 'providers/antora_controller.dart';
import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/reference_screen.dart';
import 'screens/topics_screen.dart';
import 'theme/app_theme.dart';

class AntoraApp extends StatefulWidget {
  const AntoraApp({super.key, this.controller});

  /// Optional controller override for testing or custom initialization.
  final AntoraController? controller;

  @override
  State<AntoraApp> createState() => _AntoraAppState();
}

class _AntoraAppState extends State<AntoraApp> {
  late final AntoraController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;
  String? _practiceTopicId;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AntoraController();
    if (!_controller.isLoaded) {
      _controller.load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        onExploreTopics: () => setState(() => _selectedIndex = 1),
        onStartPractice: () => setState(() => _selectedIndex = 2),
        onOpenReference: () => setState(() => _selectedIndex = 3),
      ),
      TopicsScreen(
        onPracticeTopic: (topicId) => setState(() {
          _practiceTopicId = topicId;
          _selectedIndex = 2;
        }),
      ),
      PracticeScreen(initialTopicId: _practiceTopicId),
      const ReferenceScreen(),
    ];

    return AntoraScope(
      controller: _controller,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final settings = _controller.settings;
          return MaterialApp(
            title: 'Antora',
            debugShowCheckedModeBanner: false,
            theme: settings.highContrast
                ? AppTheme.lightHighContrast
                : AppTheme.light,
            darkTheme: settings.highContrast
                ? AppTheme.darkHighContrast
                : AppTheme.dark,
            themeMode: settings.themeMode,
            builder: (context, child) {
              if (!settings.largeText) return child ?? const SizedBox.shrink();
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: media.textScaler.clamp(
                    minScaleFactor: 1.15,
                    maxScaleFactor: 1.45,
                  ),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: Scaffold(
              body: IndexedStack(index: _selectedIndex, children: destinations),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) =>
                    setState(() => _selectedIndex = index),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.category_outlined),
                    selectedIcon: Icon(Icons.category),
                    label: 'Topics',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.quiz_outlined),
                    selectedIcon: Icon(Icons.quiz),
                    label: 'Practice',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.bookmarks_outlined),
                    selectedIcon: Icon(Icons.bookmarks),
                    label: 'Reference',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
