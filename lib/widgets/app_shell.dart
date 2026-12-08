import 'package:material_ui/material_ui.dart';

import '../config/theme.dart';
import '../modules/auth/screens/profile_page.dart';
import '../modules/catalog/screens/catalog_page.dart';
import '../modules/garden/screens/my_garden_page.dart';
import '../modules/home/screens/home_page.dart';
import '../modules/recommendation/screens/recommendation_page.dart';
import 'growmatch_drawer.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selectedIndex;

  static const List<String> _tabTitles = [
    'GrowMatch',
    'Plant Catalog',
    'Plant Recommendation',
    'My Garden',
    'Profile',
  ];

  // Not const: HomePage needs _selectTab so its buttons can switch tabs.
  late final List<Widget> _pages = [
    HomePage(onSelectTab: _selectTab),
    const CatalogPage(),
    const RecommendationPage(),
    MyGardenPage(onExploreCatalog: () => _selectTab(1)),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _selectedIndex == 0
            ? Image.asset(
                'assets/images/logo.png',
                height: 26,
                fit: BoxFit.contain,
              )
            : Text(_tabTitles[_selectedIndex]),
      ),
      drawer: GrowMatchDrawer(
        selectedTabIndex: _selectedIndex,
        onSelectTab: _selectTab,
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: GrowMatchBottomNav(
        selectedIndex: _selectedIndex,
        onSelectTab: _selectTab,
      ),
    );
  }
}

/// Custom bottom navigation bar matching GrowMatch-Mobile Figma design.
class GrowMatchBottomNav extends StatelessWidget {
  const GrowMatchBottomNav({
    required this.selectedIndex,
    required this.onSelectTab,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: GrowMatchColors.paper,
        border: Border(top: BorderSide(color: GrowMatchColors.primary20)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  selected: selectedIndex == 0,
                  onTap: () => onSelectTab(0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.book_outlined,
                  label: 'Catalog',
                  selected: selectedIndex == 1,
                  onTap: () => onSelectTab(1),
                ),
              ),
              Expanded(
                child: _CenterMatchNavItem(
                  selected: selectedIndex == 2,
                  onTap: () => onSelectTab(2),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.yard_outlined,
                  label: 'Garden',
                  selected: selectedIndex == 3,
                  onTap: () => onSelectTab(3),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                  selected: selectedIndex == 4,
                  onTap: () => onSelectTab(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? GrowMatchColors.accentBase
                    : Colors.transparent,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected
                    ? GrowMatchColors.secondary20
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 22,
                color: selected
                    ? GrowMatchColors.primaryBase
                    : GrowMatchColors.primary40,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? GrowMatchColors.primaryBase
                    : GrowMatchColors.primary40,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterMatchNavItem extends StatelessWidget {
  const _CenterMatchNavItem({
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = selected
        ? GrowMatchColors.accentBase
        : GrowMatchColors.primaryBase;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: bgColor.withValues(alpha: selected ? 0.35 : 0.18),
                    blurRadius: selected ? 14 : 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome_outlined,
                size: 24,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Match',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: GrowMatchTheme.bodyFont,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? GrowMatchColors.primaryBase
                    : GrowMatchColors.primary40,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
