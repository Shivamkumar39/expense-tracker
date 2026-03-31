import 'package:flutter/material.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';

class AppNavigation extends StatelessWidget {
  final int currentIndex;

  const AppNavigation({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;

    if (isTablet) {
      return NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => _navigate(context, index),
        labelType: NavigationRailLabelType.all,
        backgroundColor: AppTheme.surface,
        indicatorColor: AppTheme.primaryContainer,
        selectedIconTheme: const IconThemeData(
          color: AppTheme.primary,
          size: 24,
        ),
        unselectedIconTheme: const IconThemeData(
          color: AppTheme.muted,
          size: 24,
        ),
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: Text('Expenses'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: Text('Reports'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: Text('Account'),
          ),
        ],
      );
    }

    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => _navigate(context, index),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: 'Expenses',
        ),
        NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart_rounded),
          label: 'Reports',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Account',
        ),
      ],
    );
  }

  void _navigate(BuildContext context, int index) {
    if (index == currentIndex) return;
    final routes = [
      AppRoutes.expensesScreen,
      AppRoutes.reportsScreen,
      AppRoutes.moreScreen,
    ];
    Navigator.pushNamedAndRemoveUntil(context, routes[index], (route) => false);
  }
}
