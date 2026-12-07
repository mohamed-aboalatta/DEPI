import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class DateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;

  const DateSelector({
    super.key,
    required this.selectedDate,
    required this.onPreviousDay,
    required this.onNextDay,
  });

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _formattedLabel() {
    final formatted = '${_months[selectedDate.month - 1]} ${selectedDate.day}';
    return _isToday(selectedDate) ? 'Today, $formatted' : formatted;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: onPreviousDay,
            icon: Icon(Icons.chevron_left_rounded, color: AppColors.greyColor),
            visualDensity: VisualDensity.compact,
          ),
          Text(_formattedLabel(), style: AppTextStyles.black14w600),
          IconButton(
            onPressed: onNextDay,
            icon: Icon(Icons.chevron_right_rounded, color: AppColors.greyColor),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}