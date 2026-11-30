import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../widgets/insights_view_body.dart';


class InsightsView extends StatelessWidget {
  const InsightsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: InsightsViewBody(),
    );
  }
}