import 'package:flutter/material.dart';
import '../styling/app_text_styles.dart';
import 'custom_text_field.dart';

class LabeledField extends StatelessWidget {
  final String label;
  final CustomTextField field;

  const LabeledField({
    super.key,
    required this.label,
    required this.field,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.black18w400),
          const SizedBox(height: 8),
          field,
        ],
      ),
    );
  }
}