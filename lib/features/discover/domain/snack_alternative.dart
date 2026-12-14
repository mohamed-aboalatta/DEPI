import 'package:equatable/equatable.dart';

import '../../nutrition/domain/nutrition_info.dart';

/// A healthier alternative with an explainable local comparison.
class SnackAlternative extends Equatable {
  const SnackAlternative({
    required this.originalName,
    required this.name,
    required this.whyBetter,
    required this.nutritionPer100g,
    required this.prepTip,
  });

  final String originalName;
  final String name;
  final String whyBetter;
  final NutritionInfo nutritionPer100g;
  final String prepTip;

  SnackAlternative copyWith({
    String? originalName,
    String? name,
    String? whyBetter,
    NutritionInfo? nutritionPer100g,
    String? prepTip,
  }) => SnackAlternative(
    originalName: originalName ?? this.originalName,
    name: name ?? this.name,
    whyBetter: whyBetter ?? this.whyBetter,
    nutritionPer100g: nutritionPer100g ?? this.nutritionPer100g,
    prepTip: prepTip ?? this.prepTip,
  );

  Map<String, Object?> toMap() => {
    'originalName': originalName,
    'name': name,
    'whyBetter': whyBetter,
    'nutritionPer100g': nutritionPer100g.toMap(),
    'prepTip': prepTip,
  };

  factory SnackAlternative.fromMap(Map<String, Object?> map) =>
      SnackAlternative(
        originalName: map['originalName'] as String? ?? '',
        name: map['name'] as String? ?? '',
        whyBetter: map['whyBetter'] as String? ?? '',
        nutritionPer100g: NutritionInfo.fromMap(
          map['nutritionPer100g'] is Map
              ? Map<String, Object?>.from(map['nutritionPer100g']! as Map)
              : null,
        ),
        prepTip: map['prepTip'] as String? ?? '',
      );

  @override
  List<Object?> get props => [
    originalName,
    name,
    whyBetter,
    nutritionPer100g,
    prepTip,
  ];
}
