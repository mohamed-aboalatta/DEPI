import 'package:flutter/material.dart';

import '../../features/diary/widgets/diary_view_body.dart';
import '../../features/home/widgets/home_view_body.dart';
import '../../features/insights/widgets/insights_view_body.dart';
import '../../features/profile/widgets/profile_view_body.dart';
import '../../features/scan/view/scan_view.dart';
import '../styling/app_colors.dart';
import 'app_bottom_nav.dart';

class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  static _MainShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<_MainShellState>();
  }

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  late final List<Widget> _pages = [
    const HomeViewBody(),
    const DiaryViewBody(),
    const ScanView(),
    const InsightsViewBody(),
    const ProfileViewBody(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 4);
  }

  void switchTab(int index) {
    if (index < 0 || index >= _pages.length) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: switchTab,
      ),
    );
  }
}