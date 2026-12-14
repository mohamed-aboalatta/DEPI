import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'ai_disclaimer.dart';
import 'app_card.dart';
import 'empty_state.dart';
import 'error_view.dart';
import 'health_score_badge.dart';
import 'loading_view.dart';
import 'macro_chip.dart';
import 'section_header.dart';

/// Debug-only visual catalog for NutriVision design components.
class DesignGalleryScreen extends StatelessWidget {
  const DesignGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const SizedBox.shrink();
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Design gallery')),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(title: 'Cards'),
              SizedBox(height: 8),
              AppCard(child: Text('A consistently padded card at 360 dp')),
              SizedBox(height: 16),
              SectionHeader(title: 'Macros'),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MacroChip(
                    label: 'Protein',
                    value: '24 g',
                    color: AppColors.protein,
                  ),
                  MacroChip(
                    label: 'Carbs',
                    value: '60 g',
                    color: AppColors.carbs,
                  ),
                  MacroChip(label: 'Fat', value: '12 g', color: AppColors.fat),
                ],
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  HealthScoreBadge(score: 3),
                  SizedBox(width: 12),
                  HealthScoreBadge(score: 7),
                  SizedBox(width: 12),
                  HealthScoreBadge(score: 9),
                ],
              ),
              SizedBox(height: 16),
              SectionHeader(title: 'States'),
              SizedBox(height: 8),
              SizedBox(height: 120, child: LoadingView(lines: 3)),
              ErrorView(message: 'Could not load sample data'),
              SizedBox(height: 16),
              EmptyState(
                icon: Icons.restaurant,
                title: 'No meals',
                subtitle: 'Log a meal to begin.',
              ),
              SizedBox(height: 16),
              AiDisclaimer(),
            ],
          ),
        ),
      ),
    );
  }
}
