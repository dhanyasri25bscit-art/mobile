import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/reference_screen.dart';
import 'screens/topics_screen.dart';
import 'theme/app_theme.dart';

class AntoraApp extends StatefulWidget {
  const AntoraApp({super.key});

  @override
  State<AntoraApp> createState() => _AntoraAppState();
}

class _AntoraAppState extends State<AntoraApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      HomeScreen(
        onExploreTopics: () => setState(() => _selectedIndex = 1),
        onStartPractice: () => setState(() => _selectedIndex = 2),
      ),
      const TopicsScreen(),
      const PracticeScreen(),
      const ReferenceScreen(),
    ];

    return MaterialApp(
      title: 'Antora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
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
  }
}
