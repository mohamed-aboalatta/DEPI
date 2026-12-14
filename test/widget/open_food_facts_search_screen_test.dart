import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_vision/core/theme/app_theme.dart';
import 'package:nutri_vision/features/nutrition/presentation/open_food_facts_search_screen.dart';

void main() {
  testWidgets('OpenFoodFactsSearchScreen displays search field and initial prompt',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const OpenFoodFactsSearchScreen(),
      ),
    );

    expect(find.text('Open Food Facts'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Search over 3 million products'), findsOneWidget);
  });
}
