import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';

/// Data model representing an Open Food Facts product item.
class OpenFoodFactsProduct {
  const OpenFoodFactsProduct({
    required this.name,
    required this.brand,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.sugar,
    this.imageUrl,
  });

  final String name;
  final String brand;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double sugar;
  final String? imageUrl;

  factory OpenFoodFactsProduct.fromJson(Map json) {
    final rawNutriments = json['nutriments'];
    final nutriments = rawNutriments is Map
        ? Map.from(rawNutriments)
        : <Object?, Object?>{};

    double parseNum(Object? value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    final rawName = json['product_name'];
    final name = rawName is String ? rawName.trim() : '';
    final rawBrands = json['brands'];
    final brands = rawBrands is String ? rawBrands.trim() : '';
    final rawSmallImg = json['image_front_small_url'];
    final rawImg = json['image_url'];
    final img = rawSmallImg is String && rawSmallImg.trim().isNotEmpty
        ? rawSmallImg.trim()
        : (rawImg is String && rawImg.trim().isNotEmpty ? rawImg.trim() : null);

    return OpenFoodFactsProduct(
      name: name.isNotEmpty ? name : 'Unknown Product',
      brand: brands.isNotEmpty ? brands : 'Unknown Brand',
      calories: parseNum(nutriments['energy-kcal_100g']),
      protein: parseNum(nutriments['proteins_100g']),
      carbs: parseNum(nutriments['carbohydrates_100g']),
      fat: parseNum(nutriments['fat_100g']),
      sugar: parseNum(nutriments['sugars_100g']),
      imageUrl: img,
    );
  }
}

/// Screen searching the Open Food Facts API using Dio.
class OpenFoodFactsSearchScreen extends StatefulWidget {
  const OpenFoodFactsSearchScreen({super.key});

  @override
  State createState() => _OpenFoodFactsSearchScreenState();
}

class _OpenFoodFactsSearchScreenState extends State<OpenFoodFactsSearchScreen> {
  final _searchController = TextEditingController();
  final _dio = Dio(
    BaseOptions(
      headers: {
        'User-Agent': 'NutriVision/1.0 (my-email@example.com)',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  bool _isLoading = false;
  String? _errorMessage;
  List<OpenFoodFactsProduct> _products = [];
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    _dio.close();
    super.dispose();
  }

  void _exitScreen() {
    FocusScope.of(context).unfocus();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/discover');
    }
  }

  Future<void> _search() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSearched = true;
    });

    try {
      final response = await _dio.get(
        'https://world.openfoodfacts.org/cgi/search.pl',
        queryParameters: {
          'search_terms': query,
          'search_simple': 1,
          'action': 'process',
          'json': 1,
          'page_size': 10,
        },
      );

      final rawData = response.data;
      final data = rawData is Map ? Map.from(rawData) : null;
      final rawProducts = data?['products'];

      if (rawProducts is List) {
        final parsed = <OpenFoodFactsProduct>[];
        for (final item in rawProducts) {
          if (item is Map) {
            parsed.add(OpenFoodFactsProduct.fromJson(item));
          }
        }

        setState(() {
          _products = parsed;
          _isLoading = false;
        });
      } else {
        setState(() {
          _products = [];
          _isLoading = false;
        });
      }
    } on Object {
      setState(() {
        _errorMessage =
        'Failed to connect to Open Food Facts. Please check your internet connection and try again.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasQuery = _searchController.text.isNotEmpty;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _exitScreen();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: _exitScreen,
          ),
          title: const Text('Open Food Facts'),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                // Search Input & Action Row
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _search(),
                          decoration: InputDecoration(
                            hintText: 'e.g. Nutella, Oats, Greek Yogurt...',
                            labelText: 'Search foods & barcodes',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: hasQuery
                                ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                                : null,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(100, 52),
                        ),
                        onPressed: _isLoading ? null : _search,
                        icon: _isLoading
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(Icons.search),
                        label: const Text('Search'),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 16),

                // Content Area
                Expanded(
                  child: _buildBody(theme, colorScheme),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ThemeData theme, ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'Searching Open Food Facts database...',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi_off_outlined,
                  size: 44,
                  color: colorScheme.error,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Something went wrong',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _search,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_hasSearched) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_outlined,
                size: 64,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
              ),
              const SizedBox(height: 16),
              Text(
                'Search over 3 million products',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Find calories, protein, carbs, fat, and sugar per 100g directly from Open Food Facts.',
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

    if (_products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.sentiment_dissatisfied,
                size: 56,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              ),
              const SizedBox(height: 14),
              Text(
                'No products found',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Try searching with a different brand or generic food name.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _products.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = _products[index];
        final hasImage = product.imageUrl != null;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasImage)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          product.imageUrl!,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: 48,
                                height: 48,
                                color: colorScheme.surfaceContainerHigh,
                                child: const Icon(Icons.fastfood, size: 22),
                              ),
                        ),
                      )
                    else
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.fastfood,
                          color: colorScheme.onPrimaryContainer,
                          size: 22,
                        ),
                      ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            product.brand,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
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
                        '${product.calories.round()} kcal',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onPrimaryContainer,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 10),
                Text(
                  'Per 100g:',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _NutrientChip(
                      label: 'Calories',
                      value: '${product.calories.round()} kcal',
                      color: AppColors.calories,
                    ),
                    _NutrientChip(
                      label: 'Protein',
                      value: '${product.protein.toStringAsFixed(1)}g',
                      color: AppColors.protein,
                    ),
                    _NutrientChip(
                      label: 'Carbs',
                      value: '${product.carbs.toStringAsFixed(1)}g',
                      color: AppColors.carbs,
                    ),
                    _NutrientChip(
                      label: 'Fat',
                      value: '${product.fat.toStringAsFixed(1)}g',
                      color: AppColors.fat,
                    ),
                    _NutrientChip(
                      label: 'Sugar',
                      value: '${product.sugar.toStringAsFixed(1)}g',
                      color: AppColors.sugar,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NutrientChip extends StatelessWidget {
  const _NutrientChip({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: RichText(
        text: TextSpan(
          text: '$label: ',
          style: TextStyle(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w700,
          ),
          children: [
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}