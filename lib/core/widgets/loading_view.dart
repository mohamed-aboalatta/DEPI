import 'package:flutter/material.dart';

/// A lightweight animated loading placeholder.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.lines = 3});

  final int lines;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Loading',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(lines, (index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: index == lines - 1 ? 0.65 : 1,
              child: Container(
                height: index == 0 ? 24 : 16,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
