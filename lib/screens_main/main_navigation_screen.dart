import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../widgets/ad_banner_widget.dart';
import 'ai_filters_screen.dart';
import 'ai_portraits_screen.dart';
import 'home_screen.dart';
import 'my_creations_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeScreen(),
    AiFiltersScreen(),
    AiPortraitsScreen(),
    MyCreationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdBannerWidget(),
          Container(
            decoration: const BoxDecoration(
              color: AppTheme.bgCardDark,
              border: Border(
                top: BorderSide(color: AppTheme.borderSubtle, width: 1),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              backgroundColor: AppTheme.bgCardDark,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppTheme.neonPink,
              unselectedItemColor: AppTheme.textMuted,
              selectedFontSize: 11.5,
              unselectedFontSize: 11,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.auto_fix_normal_outlined),
                  activeIcon: Icon(Icons.auto_fix_high_rounded),
                  label: 'AI Filters',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.portrait_outlined),
                  activeIcon: Icon(Icons.portrait_rounded),
                  label: 'AI Portraits',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.photo_library_outlined),
                  activeIcon: Icon(Icons.photo_library_rounded),
                  label: 'My Creations',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined),
                  activeIcon: Icon(Icons.settings_rounded),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
