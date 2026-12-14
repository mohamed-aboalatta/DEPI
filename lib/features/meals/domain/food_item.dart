import 'package:equatable/equatable.dart';

import '../../nutrition/domain/nutrition_info.dart';

enum FoodSource { aiEstimate, usda, openFoodFacts, manual }

/// A named food portion and its nutrition values.
class FoodItem extends Equatable {
  const FoodItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.nutrition,
    this.source = FoodSource.manual,
  });

  final String name;
  final double quantity;
  final String unit;
  final NutritionInfo nutrition;
  final FoodSource source;

  FoodItem copyWith({
    String? name,
    double? quantity,
    String? unit,
    NutritionInfo? nutrition,
    FoodSource? source,
  }) => FoodItem(
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    unit: unit ?? this.unit,
    nutrition: nutrition ?? this.nutrition,
    source: source ?? this.source,
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'nutrition': nutrition.toMap(),
    'source': source.name,
  };

  factory FoodItem.fromMap(Map<String, Object?> map) => FoodItem(
    name: map['name'] as String? ?? '',
    quantity: (map['quantity'] is num)
        ? (map['quantity']! as num).toDouble()
        : 0,
    unit: map['unit'] as String? ?? 'g',
    nutrition: NutritionInfo.fromMap(
      map['nutrition'] is Map
          ? Map<String, Object?>.from(map['nutrition']! as Map)
          : null,
    ),
    source: FoodSource.values.firstWhere(
      (value) => value.name == map['source'],
      orElse: () => FoodSource.manual,
    ),
  );

  @override
  List<Object?> get props => [name, quantity, unit, nutrition, source];
}
