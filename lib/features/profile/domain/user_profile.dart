import 'package:equatable/equatable.dart';

import '../../../core/utils/timestamp_mapper.dart';
import 'dietary_restriction.dart';

/// Persisted dietary and goal profile for a user.
class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.restrictions,
    required this.allergies,
    required this.calorieGoal,
    required this.proteinGoalG,
    required this.carbsGoalG,
    required this.fatGoalG,
    required this.createdAt,
    this.age,
    this.sex,
    this.heightCm,
    this.weightKg,
    this.activityLevel,
    this.themeMode = 'system',
  });

  final String uid;
  final String displayName;
  final List<DietaryRestriction> restrictions;
  final List<String> allergies;
  final double calorieGoal;
  final double proteinGoalG;
  final double carbsGoalG;
  final double fatGoalG;
  final int? age;
  final String? sex;
  final double? heightCm;
  final double? weightKg;
  final String? activityLevel;
  final String themeMode;
  final DateTime createdAt;

  UserProfile copyWith({
    String? uid,
    String? displayName,
    List<DietaryRestriction>? restrictions,
    List<String>? allergies,
    double? calorieGoal,
    double? proteinGoalG,
    double? carbsGoalG,
    double? fatGoalG,
    int? age,
    String? sex,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
    String? themeMode,
    DateTime? createdAt,
  }) => UserProfile(
    uid: uid ?? this.uid,
    displayName: displayName ?? this.displayName,
    restrictions: restrictions ?? this.restrictions,
    allergies: allergies ?? this.allergies,
    calorieGoal: calorieGoal ?? this.calorieGoal,
    proteinGoalG: proteinGoalG ?? this.proteinGoalG,
    carbsGoalG: carbsGoalG ?? this.carbsGoalG,
    fatGoalG: fatGoalG ?? this.fatGoalG,
    age: age ?? this.age,
    sex: sex ?? this.sex,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    activityLevel: activityLevel ?? this.activityLevel,
    themeMode: themeMode ?? this.themeMode,
    createdAt: createdAt ?? this.createdAt,
  );

  Map<String, Object?> toMap() => {
    'uid': uid,
    'displayName': displayName,
    'restrictions': restrictions.map((value) => value.name).toList(),
    'allergies': allergies,
    'calorieGoal': calorieGoal,
    'proteinGoalG': proteinGoalG,
    'carbsGoalG': carbsGoalG,
    'fatGoalG': fatGoalG,
    'age': age,
    'sex': sex,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'activityLevel': activityLevel,
    'themeMode': themeMode,
    'createdAt': dateTimeToMap(createdAt),
  };

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
    uid: map['uid'] as String? ?? '',
    displayName: map['displayName'] as String? ?? '',
    restrictions: (map['restrictions'] is List)
        ? (map['restrictions']! as List)
              .whereType<String>()
              .map(
                (name) => DietaryRestriction.values.firstWhere(
                  (value) => value.name == name,
                  orElse: () => DietaryRestriction.vegetarian,
                ),
              )
              .toList()
        : const [],
    allergies: (map['allergies'] is List)
        ? (map['allergies']! as List).whereType<String>().toList()
        : const [],
    calorieGoal: (map['calorieGoal'] as num?)?.toDouble() ?? 2000,
    proteinGoalG: (map['proteinGoalG'] as num?)?.toDouble() ?? 100,
    carbsGoalG: (map['carbsGoalG'] as num?)?.toDouble() ?? 250,
    fatGoalG: (map['fatGoalG'] as num?)?.toDouble() ?? 67,
    age: (map['age'] as num?)?.toInt(),
    sex: map['sex'] as String?,
    heightCm: (map['heightCm'] as num?)?.toDouble(),
    weightKg: (map['weightKg'] as num?)?.toDouble(),
    activityLevel: map['activityLevel'] as String?,
    themeMode: map['themeMode'] as String? ?? 'system',
    createdAt: dateTimeFromMap(map['createdAt']),
  );

  @override
  List<Object?> get props => [
    uid,
    displayName,
    restrictions,
    allergies,
    calorieGoal,
    proteinGoalG,
    carbsGoalG,
    fatGoalG,
    age,
    sex,
    heightCm,
    weightKg,
    activityLevel,
    themeMode,
    createdAt,
  ];
}
