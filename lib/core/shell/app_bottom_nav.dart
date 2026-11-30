import 'package:flutter/material.dart';

import '../styling/app_colors.dart';
import '../styling/app_text_styles.dart';
import '../widgets/spacing_widget.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    (Icons.home_outlined, Icons.home_rounded, 'Home'),
    (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Diary'),
    (Icons.crop_free_rounded, Icons.crop_free_rounded, 'Scan'),
    (Icons.show_chart_rounded, Icons.show_chart_rounded, 'Insights'),
    (Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(top: BorderSide(color: AppColors.colorDDE7E2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final selected = i == currentIndex;
              final isScan = i == 2;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 38,
                        height: 30,
                        decoration: BoxDecoration(
                          color: isScan
                              ? AppColors.greenColor
                              : (selected
                              ? AppColors.colorE8F8EF
                              : Colors.transparent),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          selected ? item.$2 : item.$1,
                          size: 20,
                          color: isScan
                              ? AppColors.whiteColor
                              : (selected
                              ? AppColors.color00A54C
                              : AppColors.greyColor),
                        ),
                      ),
                      const HeightSpace(3),
                      Text(
                        item.$3,
                        style: selected
                            ? AppTextStyles.color00A54C11w500
                            : AppTextStyles.grey11w400,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}