import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';

class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
  });

  static const _primaryRed = Color(0xFFCC1E1E);

  static const List<String> _routes = [
    '/home',
    '/create_request',
    '/search_donors',
    '/hospital_approx',
    '/profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          if (index == currentIndex) {
            return;
          }

          Navigator.pushReplacementNamed(context, _routes[index]);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: _primaryRed,
        unselectedItemColor: Colors.black38,
        selectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const _ActiveNavIcon(icon: Icons.home),
            label: context.tr('nav_home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.water_drop_outlined),
            activeIcon: const _ActiveNavIcon(icon: Icons.water_drop_outlined),
            label: context.tr('nav_requests'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.people_outline),
            activeIcon: const _ActiveNavIcon(icon: Icons.people_outline),
            label: context.tr('nav_donors'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.local_hospital_outlined),
            activeIcon: const _ActiveNavIcon(icon: Icons.local_hospital_outlined),
            label: context.tr('nav_hospitals'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            activeIcon: const _ActiveNavIcon(icon: Icons.person_outline),
            label: context.tr('nav_profile'),
          ),
        ],
      ),
    );
  }
}

class _ActiveNavIcon extends StatelessWidget {
  final IconData icon;

  const _ActiveNavIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: AppBottomNavigationBar._primaryRed,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}