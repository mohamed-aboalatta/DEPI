import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ai_disclaimer.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../nutrition/domain/nutrition_info.dart';
import '../domain/food_item.dart';
import '../domain/meal.dart';
import 'log_meal_controller.dart';

final logMealControllerProvider = NotifierProvider(LogMealController.new);

/// Core free-text meal analysis and manual fallback flow with modern UI.
class LogMealScreen extends ConsumerStatefulWidget {
  const LogMealScreen({super.key});

  @override
  ConsumerState createState() => _LogMealScreenState();
}

class _LogMealScreenState extends ConsumerState {
  late final TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    final initialText = ref.read(logMealControllerProvider).description;
    _descriptionController = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _exitToDashboard() {
    FocusScope.of(context).unfocus();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(logMealControllerProvider, (previous, next) {
      if (_descriptionController.text != next.description) {
        _descriptionController.value = TextEditingValue(
          text: next.description,
          selection: TextSelection.collapsed(offset: next.description.length),
        );
      }
    });

    final state = ref.watch(logMealControllerProvider);
    final controller = ref.read(logMealControllerProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    var totalCalories = 0.0;
    var totalProtein = 0.0;
    var totalCarbs = 0.0;
    var totalFat = 0.0;

    final validItems = [];
    for (final rawItem in state.items) {
      if (rawItem is FoodItem) {
        validItems.add(rawItem);
        totalCalories += rawItem.nutrition.calories;
        totalProtein += rawItem.nutrition.proteinG;
        totalCarbs += rawItem.nutrition.carbsG;
        totalFat += rawItem.nutrition.fatG;
      }
    }

    final isAnalyzing = state.status == LogMealStatus.analyzing;
    final isSaving = state.status == LogMealStatus.saving;
    final isError = state.status == LogMealStatus.error;
    final showReview =
        state.status == LogMealStatus.review ||
            state.status == LogMealStatus.saving ||
            state.status == LogMealStatus.saved;
    final canAnalyze = state.description.trim().length >= 3 && !isAnalyzing;
    final hasDescription = _descriptionController.text.isNotEmpty;

    final itemCards = [];
    for (var index = 0; index < validItems.length; index++) {
      final item = validItems[index] as FoodItem;
      itemCards.add(
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${item.quantity} ${item.unit} · '
                          '${item.nutrition.calories.round()} kcal '
                          '(${item.nutrition.proteinG.round()}g P / '
                          '${item.nutrition.carbsG.round()}g C / '
                          '${item.nutrition.fatG.round()}g F)',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove item',
                icon: const Icon(Icons.close, size: 18),
                onPressed: isSaving ? null : () => controller.removeItem(index),
              ),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _exitToDashboard();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Log Meal'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: _exitToDashboard,
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                // Meal Type Selector
                Text(
                  'Meal Type',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                SegmentedButton(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: MealType.breakfast,
                      icon: Icon(Icons.wb_sunny_outlined, size: 16),
                      label: Text('Breakfast'),
                    ),
                    ButtonSegment(
                      value: MealType.lunch,
                      icon: Icon(Icons.lunch_dining_outlined, size: 16),
                      label: Text('Lunch'),
                    ),
                    ButtonSegment(
                      value: MealType.dinner,
                      icon: Icon(Icons.dinner_dining_outlined, size: 16),
                      label: Text('Dinner'),
                    ),
                    ButtonSegment(
                      value: MealType.snack,
                      icon: Icon(Icons.apple_outlined, size: 16),
                      label: Text('Snack'),
                    ),
                  ],
                  selected: {state.mealType},
                  onSelectionChanged: (values) =>
                      controller.updateMealType(values.first),
                ),
                const SizedBox(height: 16),

                // Description Input
                Text(
                  'What did you eat?',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText:
                    'e.g. 2 boiled eggs, whole-wheat toast with butter, a banana and green tea',
                    labelText: 'Describe your meal in natural language',
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 50),
                      child: Icon(Icons.edit_note),
                    ),
                    suffixIcon: hasDescription
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _descriptionController.clear();
                        controller.updateDescription('');
                        setState(() {});
                      },
                    )
                        : null,
                  ),
                  onChanged: (value) {
                    controller.updateDescription(value);
                    setState(() {});
                  },
                ),
                const SizedBox(height: 14),

                // Analyze Button
                FilledButton.icon(
                  onPressed: canAnalyze ? controller.analyze : null,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Analyze Nutrition with AI'),
                ),

                if (isAnalyzing) ...[
                  const SizedBox(height: 20),
                  const LoadingView(lines: 4),
                  Center(
                    child: TextButton(
                      onPressed: controller.cancel,
                      child: const Text('Cancel Analysis'),
                    ),
                  ),
                ],

                if (isError) ...[
                  const SizedBox(height: 16),
                  ErrorView(
                    message: 'The meal could not be analyzed.',
                    onRetry: controller.analyze,
                  ),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        controller.setManualItems([
                          const FoodItem(
                            name: 'Custom meal item',
                            quantity: 1,
                            unit: 'serving',
                            nutrition: NutritionInfo(
                              calories: 350,
                              proteinG: 20,
                              carbsG: 40,
                              fatG: 10,
                            ),
                            source: FoodSource.manual,
                          ),
                        ]);
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text('Enter details manually'),
                    ),
                  ),
                ],

                if (showReview) ...[
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Nutrition Breakdown',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${totalCalories.round()} kcal',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _NutrientBadge(
                                  label: 'Protein',
                                  value: '${totalProtein.round()}g',
                                  color: AppColors.protein,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _NutrientBadge(
                                  label: 'Carbs',
                                  value: '${totalCarbs.round()}g',
                                  color: AppColors.carbs,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _NutrientBadge(
                                  label: 'Fat',
                                  value: '${totalFat.round()}g',
                                  color: AppColors.fat,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Detected Items (${validItems.length})',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: isSaving
                                    ? null
                                    : controller.addManualItem,
                                icon: const Icon(Icons.add, size: 18),
                                label: const Text('Add Item'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final card in itemCards) card,
                        ],
                      ),
                    ),
                  ),
                  if (state.advice.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.tips_and_updates_outlined,
                                  size: 20,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'AI Nutritional Feedback',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.advice,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            const AiDisclaimer(),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: isSaving
                        ? null
                        : () async {
                      await controller.save();
                      if (!context.mounted) return;
                      final latestStatus =
                          ref.read(logMealControllerProvider).status;
                      if (latestStatus == LogMealStatus.saved) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Meal saved successfully!'),
                          ),
                        );
                        context.go('/dashboard');
                      }
                    },
                    icon: isSaving
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.check_circle_outline),
                    label: const Text('Save to Daily Diary'),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NutrientBadge extends StatelessWidget {
  const _NutrientBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}