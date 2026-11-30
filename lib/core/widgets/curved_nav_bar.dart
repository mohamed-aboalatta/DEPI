import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';

import '../../features/home/view/home_view.dart';
import '../styling/app_colors.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  final List<Widget> screen = const [
    HomeView(),
    Center(child: Text('Diary')),
    Center(child: Text('Scan')),
    Center(child: Text('Insights')),
    Center(child: Text('Profile')),
  ];
  int currIndex = 0;

  Widget _item(IconData icon, String label, int index) {
    final selected = currIndex == index;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: selected ? 28 : 24,
          color: selected ? AppColors.greenColor : Colors.white,
        ),
        if (!selected)
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screen[currIndex],
      bottomNavigationBar: CurvedNavigationBar(
        height: 65,
        index: currIndex,
        backgroundColor: Colors.white,
        buttonBackgroundColor: Colors.white,
        color: AppColors.greenColor,
        items: [
          _item(Icons.home_outlined, 'Home', 0),
          _item(Icons.menu_book_outlined, 'Diary', 1),
          _item(Icons.crop_free, 'Scan', 2),
          _item(Icons.show_chart, 'Insights', 3),
          _item(Icons.person_outline, 'Profile', 4),
        ],
        onTap: (index) => setState(() => currIndex = index),
      ),
    );
  }
}