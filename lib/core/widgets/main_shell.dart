import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import '../../features/home/widgets/home_view_body.dart';
import '../styling/app_colors.dart';
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeViewBody(),
    Center(child: Text('Diary')),
    Center(child: Text('Scan')),
    Center(child: Text('Insights')),
    Center(child: Text('Profile')),
  ];

  Widget _item(IconData icon, String label, int index) {
    final selected = _currentIndex == index;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: selected ? 28 : 24,
          color: selected ? AppColors.greenColor : AppColors.whiteColor,
        ),
        if (!selected)
          Text(
            label,
            style: TextStyle(color: AppColors.whiteColor, fontSize: 10),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: CurvedNavigationBar(
        height: 65,
        index: _currentIndex,
        backgroundColor: AppColors.backgroundColor,
        buttonBackgroundColor: AppColors.whiteColor,
        color: AppColors.greenColor,
        items: [
          _item(Icons.home_outlined, 'Home', 0),
          _item(Icons.menu_book_outlined, 'Diary', 1),
          _item(Icons.crop_free, 'Scan', 2),
          _item(Icons.show_chart, 'Insights', 3),
          _item(Icons.person_outline, 'Profile', 4),
        ],
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}