import 'package:flutter/material.dart';
import 'package:recipie_explorer_app/screens/favorites_screen.dart';
import 'package:recipie_explorer_app/screens/home_screen.dart';
import 'package:recipie_explorer_app/screens/profile_screen.dart';
import 'package:recipie_explorer_app/screens/search_screen.dart';

/// Connects each button in the bottom bar to its screen.
class MainTabs extends StatefulWidget {
  const MainTabs({super.key});

  @override
  State<MainTabs> createState() => _MainTabsState();
}

class _MainTabsState extends State<MainTabs> {
  int _selectedTab = 0; // The first tab is Home.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps the search text when we switch tabs.
      body: IndexedStack(
        index: _selectedTab,
        children: [
          const HomeScreen(),
          const SearchScreen(),
          // Build Favorites when opened so it reads the latest saved IDs.
          if (_selectedTab == 2)
            const FavoritesScreen()
          else
            const SizedBox.shrink(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          FocusScope.of(context).unfocus();
          setState(() {
            _selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
