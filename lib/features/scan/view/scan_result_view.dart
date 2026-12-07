import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/styling/app_colors.dart';
import '../../../core/styling/app_text_styles.dart';
import '../../../core/widgets/spacing_widget.dart';
import '../widgets/food_analyzer_services.dart';

class ScanResultView extends StatefulWidget {
  final FoodNutritionResult result;
  final String imagePath;

  const ScanResultView({
    super.key,
    required this.result,
    required this.imagePath,
  });

  @override
  State<ScanResultView> createState() => _ScanResultViewState();
}

class _ScanResultViewState extends State<ScanResultView> {
  bool _isSaving = false;

  Future<String> _saveImageLocally(String sourcePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final mealsDir = Directory('${appDir.path}/meal_images');
    if (!await mealsDir.exists()) {
      await mealsDir.create(recursive: true);
    }

    final extension = sourcePath.contains('.')
        ? '.${sourcePath.split('.').last.toLowerCase()}'
        : '.jpg';
    final fileName = 'meal_${DateTime.now().millisecondsSinceEpoch}$extension';
    final targetPath = '${mealsDir.path}/$fileName';

    final copiedFile = await File(sourcePath).copy(targetPath);
    return copiedFile.path;
  }

  Future<void> _saveMealToFirestore() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final result = widget.result;

      // 1. نسخ الصورة لمجلد ثابت داخل التطبيق
      final savedImagePath = await _saveImageLocally(widget.imagePath);

      // 2. حفظ بيانات الوجبة + المسار المحلي الثابت في Firestore
      await FirebaseFirestore.instance.collection('meals').add({
        if (uid != null) 'userId': uid,
        'imagePath': savedImagePath,
        'mealName': result.mealName?.isNotEmpty == true
            ? result.mealName!
            : 'Analyzed Meal',
        'totalCalories': result.totalCalories,
        'totalProteinG': result.totalProteinG,
        'totalCarbsG': result.totalCarbsG,
        'totalFatG': result.totalFatG,
        'notes': result.notes,
        'items': result.items
            .map(
              (item) => {
            'name': item.name,
            'estimatedGrams': item.estimatedGrams,
            'calories': item.calories,
            'proteinG': item.proteinG,
          },
        )
            .toList(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Meal saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save meal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        title: Text('Meal Nutrition', style: AppTextStyles.black20w700),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: SizedBox(
            height: 50,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveMealToFirestore,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.greenColor,
                foregroundColor: AppColors.whiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
                  : const Text(
                'Save Meal',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.file(
                File(widget.imagePath),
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
                  child: _MacroTile(
                    label: 'Calories',
                    value: '${result.totalCalories.toStringAsFixed(0)} kcal',
                  ),
                ),
                const WidthSpace(8),
                Expanded(
                  child: _MacroTile(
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
                  child: _MacroTile(
                    label: 'Carbs',
                    value: '${result.totalCarbsG.toStringAsFixed(1)} g',
                  ),
                ),
                const WidthSpace(8),
                Expanded(
                  child: _MacroTile(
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
      ),
    );
  }
}

class _MacroTile extends StatelessWidget {
  final String label;
  final String value;

  const _MacroTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.colorDDE7E2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.grey12w400),
          const HeightSpace(4),
          Text(value, style: AppTextStyles.black16w600),
        ],
      ),
    );
  }
}