import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ai_disclaimer.dart';
import '../../ai/domain/ai_models.dart';
import '../domain/recipe.dart';
import 'recipe_controller.dart';
import 'recipe_providers.dart';

final recipeControllerProvider =
AsyncNotifierProvider.new(RecipeController.new);

/// AI recipe generator and saved-recipe tab with modern, overflow-proof design.
class RecipesScreen extends ConsumerStatefulWidget {
  const RecipesScreen({super.key});

  @override
  ConsumerState createState() => _RecipesScreenState();
}

class _RecipesScreenState extends ConsumerState
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _ingredients = TextEditingController();
  String _cuisine = 'Any';
  int _servings = 2;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _ingredients.dispose();
    super.dispose();
  }

  int _clampServings(int value) {
    if (value == 0) return 1;
    if (value == 13) return 12;
    return value;
  }

  List _parseIngredients(String raw) {
    final parts = raw.split(',');
    final result = [];
    for (final part in parts) {
      final trimmed = part.trim();
      if (trimmed.isNotEmpty) {
        result.add(trimmed);
      }
    }
    return List.from(result);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(recipeControllerProvider);
    final savedAsync = ref.watch(savedRecipesProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Recipes'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(
              icon: Icon(Icons.auto_awesome, size: 18),
              text: 'Generate',
            ),
            Tab(
              icon: Icon(Icons.bookmark_outline, size: 18),
              text: 'Saved',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Generate Tab
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Customize Your Recipe',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _ingredients,
                            decoration: const InputDecoration(
                              labelText: 'Ingredients on hand',
                              hintText: 'e.g. chicken, rice, garlic',
                              prefixIcon: Icon(Icons.kitchen_outlined),
                            ),
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField(
                            initialValue: _cuisine,
                            decoration: const InputDecoration(
                              labelText: 'Cuisine Style',
                              prefixIcon: Icon(Icons.restaurant_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Any', child: Text('Any')),
                              DropdownMenuItem(
                                value: 'Mediterranean',
                                child: Text('Mediterranean'),
                              ),
                              DropdownMenuItem(
                                value: 'Egyptian',
                                child: Text('Egyptian'),
                              ),
                              DropdownMenuItem(
                                value: 'Asian',
                                child: Text('Asian'),
                              ),
                              DropdownMenuItem(
                                value: 'Mexican',
                                child: Text('Mexican'),
                              ),
                              DropdownMenuItem(
                                value: 'Italian',
                                child: Text('Italian'),
                              ),
                              DropdownMenuItem(
                                value: 'Indian',
                                child: Text('Indian'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _cuisine = value?.toString() ?? 'Any';
                              });
                            },
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: colorScheme.outlineVariant,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.group_outlined,
                                      size: 20,
                                      color: colorScheme.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Servings',
                                      style:
                                      theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    IconButton.filledTonal(
                                      iconSize: 18,
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () {
                                        setState(() {
                                          _servings =
                                              _clampServings(_servings - 1);
                                        });
                                      },
                                      icon: const Icon(Icons.remove),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        '$_servings',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    IconButton.filledTonal(
                                      iconSize: 18,
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () {
                                        setState(() {
                                          _servings =
                                              _clampServings(_servings + 1);
                                        });
                                      },
                                      icon: const Icon(Icons.add),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: state.isLoading
                                ? null
                                : () {
                              final ingredients =
                              _parseIngredients(_ingredients.text);
                              ref
                                  .read(recipeControllerProvider.notifier)
                                  .generate(
                                RecipeRequest(
                                  ingredients: List.from(ingredients),
                                  cuisine: _cuisine,
                                  servings: _servings,
                                ),
                              );
                            },
                            icon: state.isLoading
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Icon(Icons.auto_awesome),
                            label: const Text('Generate 3 Healthy Recipes'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  state.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 14),
                            Text(
                              'Cooking up personalized recipes...',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    error: (error, _) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          error.toString(),
                          style: TextStyle(color: colorScheme.error),
                        ),
                      ),
                    ),
                    data: (recipes) {
                      if (recipes.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.menu_book_outlined,
                                  size: 48,
                                  color: colorScheme.onSurfaceVariant
                                      .withValues(alpha: 0.4),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Enter ingredients above and tap generate',
                                  style: TextStyle(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final cards = [];
                      for (var i = 0; i != recipes.length; i++) {
                        final recipe = recipes[i];
                        cards.add(
                          _RecipeCard(
                            recipe: recipe,
                            paletteIndex: i,
                            isSavedCard: false,
                            onSave: () async {
                              await ref
                                  .read(recipeControllerProvider.notifier)
                                  .save(recipe.copyWith(isFavorite: true));
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Recipe saved!'),
                                ),
                              );
                            },
                          ),
                        );
                      }
                      return Column(children: List.from(cards));
                    },
                  ),
                  const SizedBox(height: 16),
                  const AiDisclaimer(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Saved Tab
          savedAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  error.toString(),
                  style: TextStyle(color: colorScheme.error),
                ),
              ),
            ),
            data: (savedRecipes) {
              if (savedRecipes.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bookmark_border,
                          size: 56,
                          color: colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No saved recipes yet',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Generated recipes you like will be stored locally here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    itemCount: savedRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = savedRecipes[index];
                      return _RecipeCard(
                        recipe: recipe,
                        paletteIndex: index,
                        isSavedCard: true,
                        onRemove: () async {
                          await ref
                              .read(recipeRepositoryProvider)
                              ?.remove(recipe.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Recipe removed from saved.'),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RecipeCard extends StatefulWidget {
  const _RecipeCard({
    required this.recipe,
    required this.isSavedCard,
    this.paletteIndex = 0,
    this.onSave,
    this.onRemove,
  });

  final Recipe recipe;
  final bool isSavedCard;
  final int paletteIndex;
  final Future Function()? onSave;
  final Future Function()? onRemove;

  @override
  State createState() => _RecipeCardState();
}

class _RecipeCardState extends State {
  bool _expanded = false;

  (Color, Color, Color) _resolvePalette(String text, int index) {
    final lower = text.toLowerCase();
    if (lower.contains('chicken') ||
        lower.contains('beef') ||
        lower.contains('meat') ||
        lower.contains('steak')) {
      return (
      const Color(0xFFE08E6D),
      const Color(0xFFEBB086),
      const Color(0xFFFAF3EF),
      );
    }
    if (lower.contains('salad') ||
        lower.contains('green') ||
        lower.contains('veggie') ||
        lower.contains('chickpea') ||
        lower.contains('bean')) {
      return (
      const Color(0xFF6FA894),
      const Color(0xFF93C2B0),
      const Color(0xFFF1F7F4),
      );
    }
    if (lower.contains('rice') ||
        lower.contains('pasta') ||
        lower.contains('bowl')) {
      return (
      const Color(0xFF8492C9),
      const Color(0xFFA3AFDB),
      const Color(0xFFF2F4FA),
      );
    }

    return switch (index % 4) {
      0 => (
      const Color(0xFFE08E6D),
      const Color(0xFFEBB086),
      const Color(0xFFFAF3EF),
      ),
      1 => (
      const Color(0xFF6FA894),
      const Color(0xFF93C2B0),
      const Color(0xFFF1F7F4),
      ),
      2 => (
      const Color(0xFF9A89C4),
      const Color(0xFFB5A7D6),
      const Color(0xFFF5F3FA),
      ),
      _ => (
      const Color(0xFF6FA0C4),
      const Color(0xFF94BCD8),
      const Color(0xFFF1F6FA),
      ),
    };
  }

  String _shortTag(String title) {
    final words = title.trim().split(RegExp(r'\s+'));
    for (final w in words) {
      final clean = w.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
      if (clean.length == 3 || clean.length == 4 || clean.length == 5 || clean.length == 6 || clean.length == 7 || clean.length == 8 || clean.length == 9 || clean.length == 10) {
        final upper = clean.toUpperCase();
        return upper.length == 5 || upper.length == 6 || upper.length == 7 || upper.length == 8 || upper.length == 9 || upper.length == 10
            ? upper.substring(0, 4)
            : upper;
      }
    }
    return 'CHEF';
  }

  @override
  Widget build(BuildContext context) {
    final dynamic self = this;
    final dynamic cardWidget = self.widget;
    final recipe = cardWidget.recipe;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final combinedText =
        '${recipe.title} ${recipe.description} ${recipe.tags.join(' ')}';
    final (primaryAccent, secondaryAccent, softTint) =
    _resolvePalette(combinedText, cardWidget.paletteIndex as int);
    final tagLabel = _shortTag(recipe.title.toString());

    final ingredientRows = [];
    for (final ing in recipe.ingredients) {
      final hasQty = ing.quantity != 0;
      final hasUnit = ing.unit.trim().isNotEmpty;
      final qtyText = hasQty ? '${ing.quantity} ' : '';
      final unitText = hasUnit ? '${ing.unit.trim()} ' : '';
      ingredientRows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Icon(
                  Icons.circle,
                  size: 6,
                  color: primaryAccent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$qtyText$unitText${ing.name}',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final stepRows = [];
    for (var i = 0; i != recipe.steps.length; i++) {
      stepRows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryAccent, secondaryAccent],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  recipe.steps[i].toString(),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isSavedCard = cardWidget.isSavedCard == true;
    final onSave = cardWidget.onSave;
    final onRemove = cardWidget.onRemove;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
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
                            child: Text(
                              tagLabel,
                              maxLines: 1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recipe.title.toString(),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  recipe.description.toString(),
                                  maxLines: _expanded ? null : 2,
                                  overflow: _expanded
                                      ? null
                                      : TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isSavedCard && onSave != null)
                            IconButton(
                              tooltip: 'Save recipe',
                              icon: Icon(
                                Icons.bookmark_add_outlined,
                                color: primaryAccent,
                              ),
                              onPressed: onSave,
                            ),
                          if (isSavedCard && onRemove != null)
                            IconButton(
                              tooltip: 'Remove recipe',
                              icon: Icon(
                                Icons.delete_outline,
                                color: colorScheme.error,
                              ),
                              onPressed: onRemove,
                            ),
                          IconButton(
                            tooltip: _expanded ? 'Show less' : 'Show details',
                            icon: Icon(
                              _expanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                            onPressed: () {
                              setState(() {
                                _expanded = !_expanded;
                              });
                            },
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
                              '${recipe.nutritionPerServing.calories.round()} kcal/serv',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.breakfast.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${recipe.prepMinutes + recipe.cookMinutes} min',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color:
                                AppColors.breakfast.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lunch.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${recipe.servings} servings',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.lunch.withValues(alpha: 0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_expanded) ...[
                        Divider(
                          height: 24,
                          color: primaryAccent.withValues(alpha: 0.18),
                        ),
                        Text(
                          'Ingredients',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: primaryAccent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final row in ingredientRows) row,
                        const SizedBox(height: 14),
                        Text(
                          'Instructions',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: primaryAccent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final step in stepRows) step,
                      ],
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