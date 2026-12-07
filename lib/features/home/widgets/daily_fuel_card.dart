import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import 'macro.dart';

class DailyFuelCard extends StatelessWidget {
  final String streakText;
  final String consumedKcalText;
  final String goalKcalText;
  final String remainingKcalText;
  final double calorieProgress;
  final String proteinText;
  final double proteinProgress;
  final String carbsText;
  final double carbsProgress;
  final String fatsText;
  final double fatsProgress;

  const DailyFuelCard({
    super.key,
    this.streakText = '3-day streak',
    this.consumedKcalText = '1,240',
    this.goalKcalText = 'of 2,000 kcal',
    this.remainingKcalText = '760 kcal left',
    this.calorieProgress = 0.62,
    this.proteinText = '68 / 100 g',
    this.proteinProgress = 0.68,
    this.carbsText = '142 / 250 g',
    this.carbsProgress = 0.57,
    this.fatsText = '42 / 65 g',
    this.fatsProgress = 0.65,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Today's fuel", style: AppTextStyles.black16w500),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.colorE8F8EF,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  streakText,
                  style: AppTextStyles.color00A54C11w500,
                ),
              ),
            ],
          ),
          const HeightSpace(10),
          Row(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: calorieProgress.clamp(0.0, 1.0),
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor: AppColors.colorE8F8EF,
                        color: AppColors.greenColor,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          consumedKcalText,
                          style: AppTextStyles.black27w700,
                        ),
                        Text(
                          goalKcalText,
                          style: AppTextStyles.grey11w400,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const WidthSpace(18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      remainingKcalText,
                      style: AppTextStyles.black14w600,
                    ),
                    const HeightSpace(10),
                    MacroProgressBar(
                      label: 'Protein',
                      text: proteinText,
                      value: proteinProgress.clamp(0.0, 1.0),
                      color: AppColors.greenColor,
                    ),
                    MacroProgressBar(
                      label: 'Carbs',
                      text: carbsText,
                      value: carbsProgress.clamp(0.0, 1.0),
                      color: AppColors.greenColor,
                    ),
                    MacroProgressBar(
                      label: 'Fats',
                      text: fatsText,
                      value: fatsProgress.clamp(0.0, 1.0),
                      color: AppColors.colorFFA000,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}