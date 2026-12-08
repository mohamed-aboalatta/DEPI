import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class PeriodToggle extends StatelessWidget {
  final bool isMonth;
  final ValueChanged<bool> onChanged;

  const PeriodToggle({
    super.key,
    required this.isMonth,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.colorEDF4F0,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Tab(
              label: 'Week',
              selected: !isMonth,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _Tab(
              label: 'Month',
              selected: isMonth,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.whiteColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: selected ? AppTextStyles.black12w500 : AppTextStyles.grey12w400,
        ),
      ),
    );
  }
}