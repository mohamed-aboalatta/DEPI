import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/food_item.dart';
import '../domain/meal.dart';
import 'meal_providers.dart';

/// Real-time responsive meal history list.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  String _resolveStatusName(Object? status) {
    if (status is Enum) return status.name.toLowerCase();
    return status?.toString().toLowerCase() ?? '';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealsAsync = ref.watch(recentMealsProvider(30));
    final syncAsync = ref.watch(syncStatusProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final syncStatus = syncAsync.asData?.value;
    final statusName = _resolveStatusName(syncStatus);
    final isSynced = statusName == 'synced';

    final rawMeals = mealsAsync.asData?.value ?? const [];
    final items = [];
    for (final rawMeal in rawMeals) {
      if (rawMeal is Meal) {
        items.add(rawMeal);
      }
    }

    Widget bodyWidget;
    if (mealsAsync.isLoading && items.isEmpty) {
      bodyWidget = const Center(child: CircularProgressIndicator());
    } else if (mealsAsync.hasError && items.isEmpty) {
      bodyWidget = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: colorScheme.error,
              ),
              const SizedBox(height: 12),
              const Text('Meals could not be loaded'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(recentMealsProvider(30)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else if (items.isEmpty) {
      bodyWidget = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.restaurant_menu_outlined,
                size: 64,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
              ),
              const SizedBox(height: 16),
              Text(
                'No meals logged yet',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your logged meals will appear here with nutritional insights.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => context.go('/log'),
                icon: const Icon(Icons.add),
                label: const Text('Log a meal now'),
              ),
            ],
          ),
        ),
      );
    } else {
      final cards = [];
      for (var index = 0; index < items.length; index++) {
        final meal = items[index] as Meal;
        cards.add(MealCard(meal: meal));
        if (index < items.length - 1) {
          cards.add(const SizedBox(height: 14));
        }
      }

      bodyWidget = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            children: [
              for (final card in cards) card,
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal History'),
        actions: [
          if (syncStatus != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSynced
                        ? colorScheme.primaryContainer
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isSynced
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isSynced ? 'Local storage' : 'Saving',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSynced
                              ? colorScheme.onPrimaryContainer
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: bodyWidget,
    );
  }
}

/// Soft pastel meal card with custom color theme, AI image or layered visual art, and macros.
class MealCard extends StatelessWidget {
  const MealCard({required this.meal, super.key});

  final Meal meal;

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

  List _extractIngredientNames() {
    final names = [];
    for (final raw in meal.items) {
      if (raw is FoodItem) {
        final trimmed = raw.name.trim();
        if (trimmed.isNotEmpty) {
          names.add(trimmed);
        }
      } else if (raw is Map) {
        final n = raw['name'];
        if (n is String && n.trim().isNotEmpty) {
          names.add(n.trim());
        }
      }
    }
    if (names.isNotEmpty) return names;

    final parts = meal.description.split(
      RegExp(r',|\band\b', caseSensitive: false),
    );
    for (final part in parts) {
      final cleaned = part.trim();
      if (cleaned.isNotEmpty) {
        names.add(cleaned);
      }
    }
    return names;
  }

  (Color, Color, Color) _resolveThemePalette(String text, MealType type) {
    final lower = text.toLowerCase();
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
    if (lower.contains('rice') || lower.contains('pasta')) {
      return (
      const Color(0xFF8492C9),
      const Color(0xFFA3AFDB),
      const Color(0xFFF2F4FA),
      );
    }

    return switch (type) {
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

  String _shortTag(List names) {
    if (names.isEmpty) return 'MEAL';
    final first = names.first.toString().trim();
    final words = first.split(RegExp(r'\s+'));
    var picked = '';
    for (final w in words) {
      final clean = w.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
      if (clean.length >= 2) {
        picked = clean.toUpperCase();
        break;
      }
    }
    if (picked.isEmpty) picked = first.toUpperCase();
    return picked.length > 4 ? picked.substring(0, 4) : picked;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mealType = _resolveMealType(meal.mealType);

    final ingredientNames = _extractIngredientNames();
    final combined = '${meal.description} ${ingredientNames.join(' ')}';
    final (primaryAccent, secondaryAccent, softTint) =
    _resolveThemePalette(combined, mealType);
    final shortCode = _shortTag(ingredientNames);
    final imageBytes = _decodeBase64Image(meal.imageBase64);

    final colorfulArtBox = Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryAccent, secondaryAccent],
        ),
        boxShadow: [
          BoxShadow(
            color: primaryAccent.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _VibrantMealArtPainter(
                lightAccent: Colors.white.withValues(alpha: 0.22),
                darkAccent: Colors.black.withValues(alpha: 0.10),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              shortCode,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
          ),
        ],
      ),
    );

    final visualWidget = imageBytes != null
        ? ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.memory(
        imageBytes,
        width: 68,
        height: 68,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => colorfulArtBox,
      ),
    )
        : colorfulArtBox;

    final previewTags = ingredientNames.take(3).toList();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            softTint.withValues(alpha: 0.55),
            colorScheme.surface,
          ],
        ),
        border: Border.all(
          color: primaryAccent.withValues(alpha: 0.24),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryAccent.withValues(alpha: 0.05),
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
                    colors: [primaryAccent, secondaryAccent],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: primaryAccent.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              mealType.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: primaryAccent,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            meal.dayKey,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          visualWidget,
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meal.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (previewTags.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      for (final tag in previewTags)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: primaryAccent.withValues(
                                              alpha: 0.09,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            tag.toString(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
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
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.protein.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${meal.totals.proteinG.round()}g P',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.protein.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.carbs.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${meal.totals.carbsG.round()}g C',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.carbs.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.fat.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${meal.totals.fatG.round()}g F',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.fat.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VibrantMealArtPainter extends CustomPainter {
  const _VibrantMealArtPainter({
    required this.lightAccent,
    required this.darkAccent,
  });

  final Color lightAccent;
  final Color darkAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final topRightCircle = Offset(size.width * 0.82, size.height * 0.18);
    final bottomLeftCircle = Offset(size.width * 0.18, size.height * 0.85);
    final center = Offset(size.width * 0.5, size.height * 0.5);

    final lightPaint = Paint()
      ..color = lightAccent
      ..style = PaintingStyle.fill;

    final darkPaint = Paint()
      ..color = darkAccent
      ..style = PaintingStyle.fill;

    final ringPaint = Paint()
      ..color = lightAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(topRightCircle, size.shortestSide * 0.24, lightPaint);
    canvas.drawCircle(bottomLeftCircle, size.shortestSide * 0.26, darkPaint);
    canvas.drawCircle(center, size.shortestSide * 0.36, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _VibrantMealArtPainter oldDelegate) =>
      oldDelegate.lightAccent != lightAccent ||
          oldDelegate.darkAccent != darkAccent;
}