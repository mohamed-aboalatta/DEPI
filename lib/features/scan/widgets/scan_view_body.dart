import 'package:flutter/material.dart';
import '../../../../../core/widgets/spacing_widget.dart';
import 'scan_action.dart';
import 'scan_disclaimer.dart';
import 'scan_header.dart';
import 'scan_intro.dart';
import 'scanner_frame.dart';

class ScanViewBody extends StatelessWidget {
  const ScanViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ScanHeader(),
            HeightSpace(16),
            ScannerFrame(),
            HeightSpace(20),
            ScanIntro(),
            HeightSpace(16),
            ScanActions(),
            HeightSpace(12),
            ScanDisclaimer(),
          ],
        ),
      ),
    );
  }
}