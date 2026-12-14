import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_vision/core/theme/app_colors.dart';
import 'package:nutri_vision/core/theme/app_theme.dart';
import 'package:nutri_vision/core/widgets/ai_disclaimer.dart';
import 'package:nutri_vision/core/widgets/empty_state.dart';
import 'package:nutri_vision/core/widgets/error_view.dart';
import 'package:nutri_vision/core/widgets/health_score_badge.dart';
import 'package:nutri_vision/core/widgets/macro_chip.dart';

void main() {
  Widget wrap(Widget child) {
    return MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 800),
        textScaler: TextScaler.linear(2),
      ),
      child: MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets('macro chip, score badge, and disclaimer render', (tester) async {
    await tester.pumpWidget(
      wrap(
        const SingleChildScrollView(
          child: Column(
            children: [
              MacroChip(
                label: 'Protein',
                value: '24 g',
                color: AppColors.protein,
              ),
              HealthScoreBadge(score: 9),
              AiDisclaimer(),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Protein 24 g'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('General guidance, not medical advice'), findsOneWidget);
  });

  testWidgets('empty and error states remain usable', (tester) async {
    var retried = false;
    await tester.pumpWidget(
      wrap(
        SingleChildScrollView(
          child: Column(
            children: [
              const EmptyState(
                icon: Icons.restaurant,
                title: 'No meals',
                subtitle: 'Log your first meal',
              ),
              ErrorView(
                message: 'Could not load',
                onRetry: () => retried = true,
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('No meals'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });
}
