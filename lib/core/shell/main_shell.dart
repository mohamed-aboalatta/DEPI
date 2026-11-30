import 'package:flutter/material.dart';

import '../../features/diary/widgets/diary_view_body.dart';
import '../../features/home/widgets/home_view_body.dart';
import '../../features/insights/widgets/insights_view_body.dart';
import '../../features/profile/widgets/profile_view_body.dart';
import '../../features/scan/widgets/scan_view_body.dart';
import '../styling/app_colors.dart';
import 'app_bottom_nav.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeViewBody(),
    DiaryViewBody(),
    ScanViewBody(),
    InsightsViewBody(),
    ProfileViewBody(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}