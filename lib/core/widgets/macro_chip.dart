import 'package:flutter/material.dart';

/// A compact labeled nutrient value.
class MacroChip extends StatelessWidget {
  const MacroChip({
    required this.label,
    required this.value,
    required this.color,
    super.key,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final contrast = color.computeLuminance() > 0.55
        ? Colors.black
        : Colors.white;
    return Semantics(
      label: '$label $value',
      child: Chip(
        label: Text(
          '$label $value',
          style: TextStyle(color: contrast, fontWeight: FontWeight.w700),
        ),
        backgroundColor: color,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
