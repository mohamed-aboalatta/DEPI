import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';

class HeaderHome extends StatelessWidget {
  final String userName;

  const HeaderHome({
    super.key,
    required this.userName,
  });

  static const _weekdays = [
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
    'SUNDAY',
  ];

  static const _months = [
    'JANUARY',
    'FEBRUARY',
    'MARCH',
    'APRIL',
    'MAY',
    'JUNE',
    'JULY',
    'AUGUST',
    'SEPTEMBER',
    'OCTOBER',
    'NOVEMBER',
    'DECEMBER',
  ];

  String _formattedDate() {
    final now = DateTime.now();
    final weekday = _weekdays[(now.weekday - 1).clamp(0, 6)];
    final month = _months[(now.month - 1).clamp(0, 11)];
    return '$weekday, $month ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    final cleanName = userName.trim().isEmpty ? 'Alex' : userName.trim();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formattedDate(),
                style: AppTextStyles.grey10w400,
              ),
              const SizedBox(height: 4),
              Text(
                'Looking good, $cleanName',
                style: AppTextStyles.black26w700,
              ),
            ],
          ),
        ),
        CircleAvatar(
          backgroundColor: AppColors.whiteColor,
          child: Icon(
            Icons.notifications_none_rounded,
            color: AppColors.blackColor,
          ),
        ),
      ],
    );
  }
}