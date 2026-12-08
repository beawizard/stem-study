import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../home/home_screen.dart';
import '../insights/insights_screen.dart';
import '../paywall/paywall_screen.dart';
import '../profile/profile_screen.dart';
import '../study/lesson_reader_screen.dart';
import '../study/math_levels_screen.dart';
import '../study/science_list_screen.dart';
import '../study/study_hub_screen.dart';
import '../study/technology_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  String? _studyCategory; // null = hub
  String? _lessonSubjectId;
  String? _lessonCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = context.read<AppState>();
      if (app.accessExpired) {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const PaywallScreen()));
      }
    });
  }

  void _openCategory(String category) {
    setState(() {
      _tab = 1;
      _studyCategory = category;
    });
  }

  /// Opens the Study page in place so the main navigation stays visible.
  void _openLesson(String subjectId, String category) {
    final name = category.trim() == 'Math' ? 'Mathematics' : category.trim();
    setState(() {
      _tab = 1;
      _lessonSubjectId = subjectId;
      _lessonCategory = name;
      _studyCategory = name;
    });
  }

  void _selectTab(int index) {
    setState(() {
      if (index == 1 && _tab == 1 && _lessonSubjectId != null) {
        _lessonSubjectId = null;
        _lessonCategory = null;
        _studyCategory = null;
      }
      _tab = index;
      if (index != 1 && _lessonSubjectId == null) {
        _studyCategory = null;
      }
    });
  }

  bool get _lessonOpen => _lessonSubjectId != null && _lessonCategory != null;

  Widget _studyPage() {
    if (_lessonOpen) {
      return LessonReaderScreen(
        key: ValueKey('${_lessonCategory!}:${_lessonSubjectId!}'),
        subjectId: _lessonSubjectId!,
        category: _lessonCategory!,
      );
    }
    return _studyBody();
  }

  Widget _studyBody() {
    switch (_studyCategory) {
      case 'Mathematics':
        return const MathLevelsScreen();
      case 'Science':
        return const ScienceListScreen(category: 'Science');
      case 'Engineering':
        return const ScienceListScreen(category: 'Engineering');
      case 'Technology':
        return const TechnologyListScreen();
      default:
        return StudyHubScreen(onSelectCategory: _openCategory);
    }
  }

  PreferredSizeWidget? _studyAppBar() {
    if (_lessonOpen || _studyCategory == null) return null;
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => setState(() => _studyCategory = null),
      ),
      title: Text(_studyCategory!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tablet = AppTheme.isTablet(context);
    final pages = <Widget>[
      HomeScreen(onOpenStudyCategory: _openCategory, onOpenLesson: _openLesson),
      _studyPage(),
      const InsightsScreen(),
      const ProfileScreen(),
    ];

    if (tablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _tab,
              onDestinationSelected: _selectTab,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'mElon',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: Text('Study'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.insights_outlined),
                  selectedIcon: Icon(Icons.insights_rounded),
                  label: Text('Insights'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  if (_tab == 1 && _studyAppBar() != null) _studyAppBar()!,
                  Expanded(child: pages[_tab]),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: _tab == 1 ? _studyAppBar() : null,
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: _compactNav(),
    );
  }

  /// 60% of the standard bar, sitting just above the home indicator.
  Widget _compactNav() {
    const items = [
      (Icons.home_outlined, Icons.home_rounded, 'Home'),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Study'),
      (Icons.insights_outlined, Icons.insights_rounded, 'Insights'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
    ];
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Material(
      color: Colors.white,
      elevation: 6,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom == 0 ? 4 : 12),
        child: SizedBox(
          height: 43,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => _selectTab(i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: _tab == i
                                ? const Color(0xFFCCFBF1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            child: Icon(
                              _tab == i ? items[i].$2 : items[i].$1,
                              size: 17,
                              color: _tab == i
                                  ? MelonColors.brand
                                  : MelonColors.muted,
                            ),
                          ),
                        ),
                        Text(
                          items[i].$3,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: _tab == i
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: _tab == i
                                ? MelonColors.brand
                                : MelonColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
