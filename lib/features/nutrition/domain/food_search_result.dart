import '../../meals/domain/food_item.dart';

/// Lightweight nutrition lookup result before full details are loaded.
class FoodSearchResult {
  const FoodSearchResult({
    required this.id,
    required this.name,
    required this.source,
    this.brand,
    this.imageUrl,
  });

  final String id;
  final String name;
  final FoodSource source;
  final String? brand;
  final String? imageUrl;
}
