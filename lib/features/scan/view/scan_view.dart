import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../widgets/scan_view_body.dart';


class ScanView extends StatelessWidget {
  const ScanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: ScanViewBody(),
    );
  }
}