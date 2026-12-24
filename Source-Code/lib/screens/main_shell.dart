import 'package:flutter/material.dart';

import '../models/count_entry.dart';
import 'count_screen.dart';
import 'dashboard_screen.dart';
import 'plants_screen.dart';
import 'reports_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  StockTransactionType _countInitialMode = StockTransactionType.addition;
  int _countModeToken = 0;

  void _openTab(int index) {
    setState(() => _index = index);
  }

  void _openCountTab(StockTransactionType mode) {
    setState(() {
      _countInitialMode = mode;
      _countModeToken += 1;
      _index = 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onOpenPlants: () => _openTab(1),
        onOpenAddition: () => _openCountTab(StockTransactionType.addition),
        onOpenSale: () => _openCountTab(StockTransactionType.sale),
        onOpenReports: () => _openTab(3),
      ),
      const PlantsScreen(),
      CountScreen(
        initialMode: _countInitialMode,
        modeToken: _countModeToken,
      ),
      const ReportsScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: IndexedStack(index: _index, children: pages)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_florist_outlined),
            selectedIcon: Icon(Icons.local_florist),
            label: 'Plants',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Count',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
