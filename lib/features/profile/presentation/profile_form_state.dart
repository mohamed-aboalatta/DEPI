import 'package:equatable/equatable.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/dietary_restriction.dart';

/// Immutable, unit-testable onboarding form state.
class ProfileFormState extends Equatable {
  const ProfileFormState({
    this.displayName = '',
    this.age,
    this.sex,
    this.heightCm,
    this.weightKg,
    this.activityLevel = 'sedentary',
    this.restrictions = const [],
    this.allergies = const [],
    this.calorieGoal = 2000,
    this.proteinPercent = 25,
    this.carbsPercent = 50,
    this.fatPercent = 25,
  });

  final String displayName;
  final int? age;
  final String? sex;
  final double? heightCm;
  final double? weightKg;
  final String activityLevel;
  final List<DietaryRestriction> restrictions;
  final List<String> allergies;
  final double calorieGoal;
  final double proteinPercent;
  final double carbsPercent;
  final double fatPercent;

  ProfileFormState copyWith({
    String? displayName,
    int? age,
    String? sex,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
    List<DietaryRestriction>? restrictions,
    List<String>? allergies,
    double? calorieGoal,
    double? proteinPercent,
    double? carbsPercent,
    double? fatPercent,
  }) => ProfileFormState(
    displayName: displayName ?? this.displayName,
    age: age ?? this.age,
    sex: sex ?? this.sex,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    activityLevel: activityLevel ?? this.activityLevel,
    restrictions: restrictions ?? this.restrictions,
    allergies: allergies ?? this.allergies,
    calorieGoal: calorieGoal ?? this.calorieGoal,
    proteinPercent: proteinPercent ?? this.proteinPercent,
    carbsPercent: carbsPercent ?? this.carbsPercent,
    fatPercent: fatPercent ?? this.fatPercent,
  );

  ValidationException? validate() {
    if (displayName.trim().isEmpty) {
      return const ValidationException('Name is required.');
    }
    if (age != null && (age! < 10 || age! > 100)) {
      return const ValidationException('Age must be between 10 and 100.');
    }
    if (heightCm != null && (heightCm! < 100 || heightCm! > 250)) {
      return const ValidationException(
        'Height must be between 100 and 250 cm.',
      );
    }
    if (weightKg != null && (weightKg! < 25 || weightKg! > 300)) {
      return const ValidationException('Weight must be between 25 and 300 kg.');
    }
    if (calorieGoal < 1000 || calorieGoal > 6000) {
      return const ValidationException(
        'Calories must be between 1000 and 6000.',
      );
    }
    if ((proteinPercent + carbsPercent + fatPercent - 100).abs() > 0.01) {
      return const ValidationException('Macro percentages must sum to 100.');
    }
    return null;
  }

  @override
  List<Object?> get props => [
    displayName,
    age,
    sex,
    heightCm,
    weightKg,
    activityLevel,
    restrictions,
    allergies,
    calorieGoal,
    proteinPercent,
    carbsPercent,
    fatPercent,
  ];
}
