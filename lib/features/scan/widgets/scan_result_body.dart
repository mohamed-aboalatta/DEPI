import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import '../widgets/food_analyzer_services.dart';
import 'scan_macro_tile.dart';

class ScanResultBody extends StatelessWidget {
  final FoodNutritionResult result;
  final String imagePath;

  const ScanResultBody({
    super.key,
    required this.result,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.file(
              File(imagePath),
              height: 210,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const HeightSpace(16),
          Text(
            result.mealName?.isNotEmpty == true
                ? result.mealName!
                : 'Analyzed Meal',
            style: AppTextStyles.black24w700,
          ),
          const HeightSpace(14),
          Row(
            children: [
              Expanded(
                child: ScanMacroTile(
                  label: 'Calories',
                  value: '${result.totalCalories.toStringAsFixed(0)} kcal',
                ),
              ),
              const WidthSpace(8),
              Expanded(
                child: ScanMacroTile(
                  label: 'Protein',
                  value: '${result.totalProteinG.toStringAsFixed(1)} g',
                ),
              ),
            ],
          ),
          const HeightSpace(8),
          Row(
            children: [
              Expanded(
                child: ScanMacroTile(
                  label: 'Carbs',
                  value: '${result.totalCarbsG.toStringAsFixed(1)} g',
                ),
              ),
              const WidthSpace(8),
              Expanded(
                child: ScanMacroTile(
                  label: 'Fat',
                  value: '${result.totalFatG.toStringAsFixed(1)} g',
                ),
              ),
            ],
          ),
          const HeightSpace(20),
          Text('Items', style: AppTextStyles.black16w600),
          const HeightSpace(8),
          ...result.items.map(
                (item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.colorDDE7E2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: AppTextStyles.black14w600),
                        const HeightSpace(2),
                        Text(
                          '~${item.estimatedGrams.toStringAsFixed(0)} g • ${item.proteinG.toStringAsFixed(1)} g protein',
                          style: AppTextStyles.grey12w400,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${item.calories.toStringAsFixed(0)} kcal',
                    style: AppTextStyles.black14w600,
                  ),
                ],
              ),
            ),
          ),
          if (result.notes.isNotEmpty) ...[
            const HeightSpace(12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.colorE8F8EF,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(result.notes, style: AppTextStyles.grey12w400),
            ),
          ],
        ],
      ),
    );
  }
}