import 'package:cognexiai_safar/features/safety/screens/safety_screen.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MyBookingsScreen(),
    SafetyScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            backgroundColor: Colors.white,
            elevation: 0,
            selectedItemColor: AppTheme.primaryColor,
            unselectedItemColor: const Color(0xFF98A2B3),
            selectedFontSize: 12,
            unselectedFontSize: 12,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                icon: _NavIcon(
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  isSelected: _selectedIndex == 0,
                ),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: _NavIcon(
                  icon: Icons.bookmark_border_rounded,
                  selectedIcon: Icons.bookmark_rounded,
                  isSelected: _selectedIndex == 1,
                ),
                label: "Bookings",
              ),
              BottomNavigationBarItem(
                icon: _NavIcon(
                  icon: Icons.shield_outlined,
                  selectedIcon: Icons.shield_rounded,
                  isSelected: _selectedIndex == 2,
                ),
                label: "Safety",
              ),
              BottomNavigationBarItem(
                icon: _NavIcon(
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                  isSelected: _selectedIndex == 3,
                ),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.icon,
    required this.selectedIcon,
    required this.isSelected,
  });

  final IconData icon;
  final IconData selectedIcon;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      width: isSelected ? 48 : 42,
      height: 32,
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? AppTheme.primaryColor.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Icon(
        isSelected ? selectedIcon : icon,
        size: 23,
      ),
    );
  }
}
