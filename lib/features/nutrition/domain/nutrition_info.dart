import 'package:equatable/equatable.dart';

/// Immutable macronutrient and micronutrient values.
class NutritionInfo extends Equatable {
  const NutritionInfo({
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.fiberG = 0,
    this.sugarG = 0,
    this.sodiumMg = 0,
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final double sugarG;
  final double sodiumMg;

  static const zero = NutritionInfo();

  NutritionInfo operator +(NutritionInfo other) => NutritionInfo(
    calories: calories + other.calories,
    proteinG: proteinG + other.proteinG,
    carbsG: carbsG + other.carbsG,
    fatG: fatG + other.fatG,
    fiberG: fiberG + other.fiberG,
    sugarG: sugarG + other.sugarG,
    sodiumMg: sodiumMg + other.sodiumMg,
  );

  NutritionInfo operator *(double factor) => NutritionInfo(
    calories: calories * factor,
    proteinG: proteinG * factor,
    carbsG: carbsG * factor,
    fatG: fatG * factor,
    fiberG: fiberG * factor,
    sugarG: sugarG * factor,
    sodiumMg: sodiumMg * factor,
  );

  NutritionInfo copyWith({
    double? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    double? sugarG,
    double? sodiumMg,
  }) => NutritionInfo(
    calories: calories ?? this.calories,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatG: fatG ?? this.fatG,
    fiberG: fiberG ?? this.fiberG,
    sugarG: sugarG ?? this.sugarG,
    sodiumMg: sodiumMg ?? this.sodiumMg,
  );

  Map<String, Object?> toMap() => {
    'calories': calories,
    'proteinG': proteinG,
    'carbsG': carbsG,
    'fatG': fatG,
    'fiberG': fiberG,
    'sugarG': sugarG,
    'sodiumMg': sodiumMg,
  };

  factory NutritionInfo.fromMap(Map<String, Object?>? map) {
    if (map == null) return zero;
    double number(String key) =>
        (map[key] is num) ? (map[key]! as num).toDouble() : 0;
    return NutritionInfo(
      calories: number('calories'),
      proteinG: number('proteinG'),
      carbsG: number('carbsG'),
      fatG: number('fatG'),
      fiberG: number('fiberG'),
      sugarG: number('sugarG'),
      sodiumMg: number('sodiumMg'),
    );
  }

  @override
  List<Object?> get props => [
    calories,
    proteinG,
    carbsG,
    fatG,
    fiberG,
    sugarG,
    sodiumMg,
  ];
}
