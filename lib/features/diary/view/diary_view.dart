import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../widgets/diary_view_body.dart';


class DiaryView extends StatelessWidget {
  const DiaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: DiaryViewBody(),
    );
  }
}