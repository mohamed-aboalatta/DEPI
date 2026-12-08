import 'package:flutter/material.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';

class ProfileDialogs {
  static showEditNameDialog(
      BuildContext context,
      String currentName,
      ) async {
    final controller = TextEditingController(text: currentName);

    final result = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.whiteColor,
        title: const Text('Edit name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter your name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();
    if (result == null || result.toString().isEmpty) {
      return null;
    }
    return result.toString();
  }

  static showEditGoalsDialog(
      BuildContext context, {
        required int currentKcal,
        required int currentProtein,
        required int currentCarbs,
        required int currentFats,
      }) async {
    final kcalCtrl = TextEditingController(text: currentKcal.toString());
    final proteinCtrl = TextEditingController(text: currentProtein.toString());
    final carbsCtrl = TextEditingController(text: currentCarbs.toString());
    final fatsCtrl = TextEditingController(text: currentFats.toString());

    final saved = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.whiteColor,
        title: const Text('Edit daily goals'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: kcalCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Calories (kcal)',
                  border: OutlineInputBorder(),
                ),
              ),
              const HeightSpace(10),
              TextField(
                controller: proteinCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Protein (g)',
                  border: OutlineInputBorder(),
                ),
              ),
              const HeightSpace(10),
              TextField(
                controller: carbsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Carbs (g)',
                  border: OutlineInputBorder(),
                ),
              ),
              const HeightSpace(10),
              TextField(
                controller: fatsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Fats (g)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    final kcal =
    (int.tryParse(kcalCtrl.text.trim()) ?? currentKcal).clamp(500, 10000);
    final protein = (int.tryParse(proteinCtrl.text.trim()) ?? currentProtein)
        .clamp(10, 500);
    final carbs =
    (int.tryParse(carbsCtrl.text.trim()) ?? currentCarbs).clamp(10, 1000);
    final fats =
    (int.tryParse(fatsCtrl.text.trim()) ?? currentFats).clamp(10, 300);

    kcalCtrl.dispose();
    proteinCtrl.dispose();
    carbsCtrl.dispose();
    fatsCtrl.dispose();

    if (saved != true) {
      return null;
    }

    return {
      'goalCalories': kcal,
      'goalProteinG': protein,
      'goalCarbsG': carbs,
      'goalFatG': fats,
    };
  }

  static showOptionPicker(
      BuildContext context, {
        required String title,
        required List<String> options,
        required String currentValue,
      }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.whiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(title, style: AppTextStyles.black16w700),
              ),
              ...options.map(
                    (opt) => ListTile(
                  title: Text(opt, style: AppTextStyles.black14w600),
                  trailing: opt == currentValue
                      ? Icon(Icons.check_rounded, color: AppColors.greenColor)
                      : null,
                  onTap: () => Navigator.pop(ctx, opt),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void showInfoSheet(
      BuildContext context,
      String title,
      String message,
      ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.whiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.black16w700),
              const HeightSpace(8),
              Text(message, style: AppTextStyles.grey12w400),
              const HeightSpace(16),
            ],
          ),
        ),
      ),
    );
  }
}