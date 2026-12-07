import 'package:flutter/material.dart';

import '../../../../../core/widgets/spacing_widget.dart';
import 'scan_action.dart';
import 'scan_disclaimer.dart';
import 'scan_header.dart';
import 'scan_intro.dart';
import 'scanner_frame.dart';

class ScanViewBody extends StatelessWidget {
  final String? pickedImagePath;

  const ScanViewBody({super.key, this.pickedImagePath});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ScanHeader(),
            const HeightSpace(16),
            ScannerFrame(imagePath: pickedImagePath),
            const HeightSpace(20),
            const ScanIntro(),
            const HeightSpace(16),
            const ScanActions(),
            const HeightSpace(12),
            const ScanDisclaimer(),
          ],
        ),
      ),
    );
  }
}