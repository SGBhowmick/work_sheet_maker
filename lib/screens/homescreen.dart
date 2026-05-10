import 'package:flutter/material.dart';
import 'package:work_sheet_maker/screens/appsettings.dart';
import 'package:work_sheet_maker/screens/entryscreen.dart';
import 'package:work_sheet_maker/screens/profile.dart';
import 'package:work_sheet_maker/screens/reportscreen.dart';

class MainLayoutScreen extends StatefulWidget {
  const MainLayoutScreen({super.key});

  @override
  State<MainLayoutScreen> createState() => _MainLayoutScreenState();
}

class _MainLayoutScreenState extends State<MainLayoutScreen> {
  int _selectedIndex = 0;

  /// We use a list of widgets.
  /// Note: To preserve state (like text typed in the Entry form),
  /// we will use a specific technique in the build method.
  final List<Widget> _screens = const [
    EntryFormPage(),
    ReportViewPage(),
    ProfileSettingsPage(),
    AppSettingsPage(),
  ];

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Use LayoutBuilder to decide between Rail (Desktop) and Bar (Mobile)
    return LayoutBuilder(
      builder: (context, constraints) {
        // Breakpoint: 640 logical pixels is a common split for mobile vs tablet
        if (constraints.maxWidth < 640) {
          return _buildMobileLayout();
        } else {
          return _buildDesktopLayout();
        }
      },
    );
  }

  // --- Mobile Layout (Bottom Navigation) ---
  Widget _buildMobileLayout() {
    return Scaffold(
      body: _buildAnimatedBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        animationDuration: const Duration(milliseconds: 800),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.edit_calendar_outlined),
            selectedIcon: Icon(Icons.edit_calendar),
            label: 'Entry',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Report',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  // --- Desktop/Tablet Layout (Side Rail) ---
  Widget _buildDesktopLayout() {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationSelected,
            labelType: NavigationRailLabelType.all,
            groupAlignment: 0.0, // Center the items vertically
            useIndicator: true,
            minWidth: 72,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Icon(
                Icons.book,
                color: Theme.of(context).colorScheme.primary,
                size: 30,
              ), // Optional App Logo
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.edit_calendar_outlined),
                selectedIcon: Icon(Icons.edit_calendar),
                label: Text('Entry'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.description_outlined),
                selectedIcon: Icon(Icons.description),
                label: Text('Report'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: Text('Profile'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: Text('Settings'),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: _buildAnimatedBody()),
        ],
      ),
    );
  }

  // --- The Animated Body Switcher ---
  Widget _buildAnimatedBody() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOutExpo,
      switchOutCurve: Curves.easeInExpo,
      // This transition builder creates a "Fade + Slide Up" effect
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05), // Starts slightly below
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      // ValueKey is CRITICAL for AnimatedSwitcher to know the widget changed
      child: KeyedSubtree(
        key: ValueKey<int>(_selectedIndex),
        child: _screens[_selectedIndex],
      ),
    );
  }
}
