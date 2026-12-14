import 'dart:convert';
import 'dart:typed_data';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../meals/domain/food_item.dart';
import '../../meals/domain/meal.dart';
import '../../profile/presentation/profile_providers.dart';
import 'dashboard_providers.dart';

/// Clean, responsive, modern nutrition dashboard.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  MealType _resolveMealType(Object? rawType) {
    if (rawType is MealType) return rawType;
    final name = rawType is String
        ? rawType.toLowerCase()
        : rawType?.toString().toLowerCase() ?? '';
    for (final candidate in MealType.values) {
      if (candidate.name.toLowerCase() == name) {
        return candidate;
      }
    }
    return MealType.snack;
  }

  double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = ref.watch(todayTotalsProvider);
    final weekly = ref.watch(weeklySeriesProvider);
    final streak = ref.watch(streakProvider);
    final profile = ref.watch(profileProvider).asData?.value;
    final rawMeals = ref.watch(todayMealsProvider).asData?.value ?? const [];

    final meals = [];
    for (final item in rawMeals) {
      if (item is Meal) {
        meals.add(item);
      }
    }

    final goal =
    _toDouble(profile?.calorieGoal) > 0 ? _toDouble(profile?.calorieGoal) : 2000.0;
    final totalCalories = _toDouble(totals.calories);
    final totalProtein = _toDouble(totals.proteinG);
    final totalCarbs = _toDouble(totals.carbsG);
    final totalFat = _toDouble(totals.fatG);

    final remaining = goal - totalCalories;
    final calorieRatio = (totalCalories / goal).clamp(0.0, 1.0);

    final proteinGoal = _toDouble(profile?.proteinGoalG) > 0
        ? _toDouble(profile?.proteinGoalG)
        : (goal * 0.25 / 4);
    final carbsGoal = _toDouble(profile?.carbsGoalG) > 0
        ? _toDouble(profile?.carbsGoalG)
        : (goal * 0.50 / 4);
    final fatGoal = _toDouble(profile?.fatGoalG) > 0
        ? _toDouble(profile?.fatGoalG)
        : (goal * 0.25 / 9);

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, MMM d').format(now);
    final ringColor = remaining < 0 ? AppColors.healthRed : colorScheme.primary;

    final displayName = profile?.displayName ?? '';
    final greetingName = displayName.isNotEmpty ? displayName : 'there';
    final streakCount = streak is num ? streak.toInt() : 0;
    final streakLabel = streakCount == 1 ? 'day' : 'days';
    final isUnderOrOnGoal = remaining >= 0;
    final statusBadgeText = isUnderOrOnGoal
        ? '${remaining.round()} kcal remaining'
        : '${(-remaining).round()} kcal over goal';

    final mealCards = [];
    for (var index = 0; index < meals.length; index++) {
      final meal = meals[index] as Meal;
      mealCards.add(
        _DashboardVibrantMealCard(
          meal: meal,
          mealType: _resolveMealType(meal.mealType),
        ),
      );
      if (index < meals.length - 1) {
        mealCards.add(const SizedBox(height: 12));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.eco_outlined, size: 24),
              ),
            ),
            const SizedBox(width: 10),
            const Text('NutriVision'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Log meal',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.go('/log'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/settings'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            children: [
              // Header Greeting & Streak
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good ${_timeGreeting()}, $greetingName',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateStr,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.breakfast.withValues(alpha: 0.14),
                          AppColors.lunch.withValues(alpha: 0.09),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.breakfast.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          size: 18,
                          color: AppColors.breakfast,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '$streakCount $streakLabel',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                            color: AppColors.breakfast,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Hero Calorie Ring Card
              _VibrantSectionCard(
                accentStart: ringColor.withValues(alpha: 0.78),
                accentEnd: AppColors.lunch.withValues(alpha: 0.65),
                tintColor: colorScheme.primaryContainer.withValues(alpha: 0.22),
                child: Row(
                  children: [
                    SizedBox(
                      width: 136,
                      height: 136,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 136,
                            height: 136,
                            child: CircularProgressIndicator(
                              value: calorieRatio,
                              strokeWidth: 12,
                              strokeCap: StrokeCap.round,
                              backgroundColor:
                              colorScheme.surfaceContainerHighest,
                              color: ringColor,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${(calorieRatio * 100).round()}%',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'of goal',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 22),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calories Today',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          RichText(
                            text: TextSpan(
                              text: '${totalCalories.round()} ',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSurface,
                              ),
                              children: [
                                TextSpan(
                                  text: '/ ${goal.round()} kcal',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: calorieRatio,
                              minHeight: 7,
                              backgroundColor:
                              colorScheme.surfaceContainerHighest,
                              color: ringColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isUnderOrOnGoal
                                    ? [
                                  colorScheme.primary.withValues(alpha: 0.11),
                                  AppColors.lunch.withValues(alpha: 0.09),
                                ]
                                    : [
                                  AppColors.healthRed.withValues(alpha: 0.12),
                                  AppColors.breakfast.withValues(alpha: 0.09),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              statusBadgeText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isUnderOrOnGoal
                                    ? colorScheme.primary
                                    : AppColors.healthRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Macro Breakdown Card
              _VibrantSectionCard(
                accentStart: AppColors.protein.withValues(alpha: 0.72),
                accentEnd: AppColors.carbs.withValues(alpha: 0.65),
                tintColor: AppColors.protein.withValues(alpha: 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Macronutrients',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Consumed / Goal',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _MacroProgressBar(
                      label: 'Protein',
                      consumed: totalProtein,
                      goal: proteinGoal,
                      color: AppColors.protein,
                    ),
                    const SizedBox(height: 12),
                    _MacroProgressBar(
                      label: 'Carbohydrates',
                      consumed: totalCarbs,
                      goal: carbsGoal,
                      color: AppColors.carbs,
                    ),
                    const SizedBox(height: 12),
                    _MacroProgressBar(
                      label: 'Fats',
                      consumed: totalFat,
                      goal: fatGoal,
                      color: AppColors.fat,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Weekly Trends Card
              _VibrantSectionCard(
                accentStart: AppColors.dinner.withValues(alpha: 0.72),
                accentEnd: colorScheme.primary.withValues(alpha: 0.65),
                tintColor: AppColors.dinner.withValues(alpha: 0.05),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '7-Day Calories',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.dinner.withValues(alpha: 0.09),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Goal: ${goal.round()} kcal',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.dinner,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 160,
                      child: _WeeklyBarChart(
                        weekly: weekly is Map ? weekly : const {},
                        goal: goal,
                        colorScheme: colorScheme,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Today's Meals Section
              _VibrantSectionCard(
                accentStart: AppColors.breakfast.withValues(alpha: 0.72),
                accentEnd: AppColors.snack.withValues(alpha: 0.65),
                tintColor: AppColors.breakfast.withValues(alpha: 0.045),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Today's Meals",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => context.go('/log'),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Meal'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (meals.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Column(
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.breakfast.withValues(alpha: 0.14),
                                      AppColors.snack.withValues(alpha: 0.14),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Center(
                                  child: Text(
                                    'MEAL',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No meals logged yet today',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.tonalIcon(
                                onPressed: () => context.go('/log'),
                                icon: const Icon(Icons.add),
                                label: const Text('Log your first meal'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          for (final card in mealCards) card,
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    return 'evening';
  }
}

class _VibrantSectionCard extends StatelessWidget {
  const _VibrantSectionCard({
    required this.accentStart,
    required this.accentEnd,
    required this.tintColor,
    required this.child,
  });

  final Color accentStart;
  final Color accentEnd;
  final Color tintColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            tintColor,
            colorScheme.surface,
          ],
        ),
        border: Border.all(
          color: accentStart.withValues(alpha: 0.22),
        ),
        boxShadow: [
          BoxShadow(
            color: accentStart.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [accentStart, accentEnd],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardVibrantMealCard extends StatelessWidget {
  const _DashboardVibrantMealCard({
    required this.meal,
    required this.mealType,
  });

  final Meal meal;
  final MealType mealType;

  Uint8List? _decodeBase64Image(String? base64Value) {
    if (base64Value == null || base64Value.trim().isEmpty) return null;
    try {
      final raw = base64Value.contains(',')
          ? base64Value.split(',').last.trim()
          : base64Value.trim();
      final bytes = base64Decode(raw);
      return bytes.isNotEmpty ? bytes : null;
    } on Object {
      return null;
    }
  }

  String _firstIngredientLabel() {
    for (final raw in meal.items) {
      if (raw is FoodItem && raw.name.trim().isNotEmpty) {
        return _shortCode(raw.name.trim());
      } else if (raw is Map) {
        final n = raw['name'];
        if (n is String && n.trim().isNotEmpty) {
          return _shortCode(n.trim());
        }
      }
    }
    if (meal.description.trim().isNotEmpty) {
      return _shortCode(meal.description.trim());
    }
    return 'MEAL';
  }

  String _shortCode(String source) {
    final words = source.split(RegExp(r'\s+'));
    var picked = '';
    for (final w in words) {
      final clean = w.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
      if (clean.length >= 2) {
        picked = clean.toUpperCase();
        break;
      }
    }
    if (picked.isEmpty) picked = source.toUpperCase();
    return picked.length > 4 ? picked.substring(0, 4) : picked;
  }

  (Color, Color, Color) _paletteForMeal() {
    final lower = meal.description.toLowerCase();
    if (lower.contains('chicken') ||
        lower.contains('meat') ||
        lower.contains('steak') ||
        lower.contains('beef')) {
      return (
      const Color(0xFFE08E6D),
      const Color(0xFFEBB086),
      const Color(0xFFFAF3EF),
      );
    }
    if (lower.contains('salad') ||
        lower.contains('green') ||
        lower.contains('veggie') ||
        lower.contains('vegetable')) {
      return (
      const Color(0xFF6FA894),
      const Color(0xFF93C2B0),
      const Color(0xFFF1F7F4),
      );
    }
    if (lower.contains('egg') ||
        lower.contains('toast') ||
        lower.contains('oat') ||
        lower.contains('yogurt')) {
      return (
      const Color(0xFFD9A65A),
      const Color(0xFFE7C182),
      const Color(0xFFFAF6EE),
      );
    }
    if (lower.contains('banana') ||
        lower.contains('apple') ||
        lower.contains('fruit') ||
        lower.contains('berry')) {
      return (
      const Color(0xFFD68AA8),
      const Color(0xFFE4ADC3),
      const Color(0xFFFAF2F6),
      );
    }
    return switch (mealType) {
      MealType.breakfast => (
      const Color(0xFFD9A65A),
      const Color(0xFFE7C182),
      const Color(0xFFFAF6EE),
      ),
      MealType.lunch => (
      const Color(0xFF6FA0C4),
      const Color(0xFF94BCD8),
      const Color(0xFFF1F6FA),
      ),
      MealType.dinner => (
      const Color(0xFF9A89C4),
      const Color(0xFFB5A7D6),
      const Color(0xFFF5F3FA),
      ),
      MealType.snack => (
      const Color(0xFF6FA894),
      const Color(0xFF93C2B0),
      const Color(0xFFF1F7F4),
      ),
      _ => (
      const Color(0xFF6FA3A6),
      const Color(0xFF92BFC2),
      const Color(0xFFF1F7F7),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (primaryAccent, secondaryAccent, softTint) = _paletteForMeal();
    final imageBytes = _decodeBase64Image(meal.imageBase64);
    final badgeText = _firstIngredientLabel();

    final artBadge = Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryAccent, secondaryAccent],
        ),
        boxShadow: [
          BoxShadow(
            color: primaryAccent.withValues(alpha: 0.16),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _MiniArtPainter(
                accent: Colors.white.withValues(alpha: 0.22),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              badgeText,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );

    final leadingVisual = imageBytes != null
        ? ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.memory(
        imageBytes,
        width: 54,
        height: 54,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => artBadge,
      ),
    )
        : artBadge;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            softTint.withValues(alpha: 0.55),
            colorScheme.surface,
          ],
        ),
        border: Border.all(
          color: primaryAccent.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          leadingVisual,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: primaryAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        mealType.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: primaryAccent,
                        ),
                      ),
                    ),
                    Text(
                      '${meal.totals.proteinG.round()}g P · '
                          '${meal.totals.carbsG.round()}g C · '
                          '${meal.totals.fatG.round()}g F',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryAccent, secondaryAccent],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${meal.totals.calories.round()} kcal',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniArtPainter extends CustomPainter {
  const _MiniArtPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.2),
      size.shortestSide * 0.22,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniArtPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class _MacroProgressBar extends StatelessWidget {
  const _MacroProgressBar({
    required this.label,
    required this.consumed,
    required this.goal,
    required this.color,
  });

  final String label;
  final double consumed;
  final double goal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.78),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text(
              '${consumed.round()}g / ${goal.round()}g',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: color.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

class _WeeklyBarChart extends StatelessWidget {
  const _WeeklyBarChart({
    required this.weekly,
    required this.goal,
    required this.colorScheme,
  });

  final Map weekly;
  final double goal;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final entries = weekly.entries.toList();
    if (entries.isEmpty) {
      return const Center(child: Text('No data for this week'));
    }

    var maxCal = goal;
    for (final e in entries) {
      final rawCalories = e.value?.calories;
      final cal = rawCalories is num
          ? rawCalories.toDouble()
          : (double.tryParse(rawCalories?.toString() ?? '') ?? 0.0);
      if (cal > maxCal) maxCal = cal;
    }

    final barGroups = [];
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      final rawCalories = entry.value?.calories;
      final cal = rawCalories is num
          ? rawCalories.toDouble()
          : (double.tryParse(rawCalories?.toString() ?? '') ?? 0.0);
      final isToday = index == entries.length - 1;

      barGroups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: cal,
              width: 16,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
              color: isToday
                  ? colorScheme.primary.withValues(alpha: 0.85)
                  : (cal >= goal
                  ? colorScheme.primary.withValues(alpha: 0.5)
                  : colorScheme.surfaceContainerHighest),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxCal * 1.15,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles:
          const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= entries.length) {
                  return const SizedBox.shrink();
                }
                final key = entries[idx].key.toString();
                final date = DateTime.tryParse('$key 00:00:00') ?? DateTime.now();
                final dayName = DateFormat('E').format(date);
                final isToday = idx == entries.length - 1;

                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    dayName,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                      color: isToday
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.from(barGroups),
      ),
    );
  }
}