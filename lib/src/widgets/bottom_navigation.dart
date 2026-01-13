/// Bottom Navigation Bar Widget
///
/// Reusable bottom navigation component with proper state management
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
  });

  static int getIndexFromPath(String path) {
    if (path.startsWith('/dashboard')) return 0;
    if (path.startsWith('/bookings')) return 1;
    if (path.startsWith('/services')) return 2;
    if (path.startsWith('/staff')) return 3;
    if (path.startsWith('/earnings')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.red,
      unselectedItemColor: Colors.grey[600],
      currentIndex: currentIndex,
      backgroundColor: Colors.white,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.book_online),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.room_service),
          label: 'Services',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.people),
          label: 'Staff',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.account_balance_wallet),
          label: 'Earnings',
        ),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/dashboard');
            break;
          case 1:
            context.go('/bookings');
            break;
          case 2:
            context.go('/services');
            break;
          case 3:
            context.go('/staff');
            break;
          case 4:
            context.go('/earnings');
            break;
        }
      },
    );
  }
}
