import 'dart:convert';

import '../../../core/errors/app_exception.dart';
import '../../nutrition/domain/nutrition_calculator.dart';
import '../../nutrition/domain/nutrition_info.dart';
import '../../profile/domain/dietary_restriction.dart';
import '../../profile/domain/user_profile.dart';

/// Defensive parser and guard for JSON returned by AI models.
class AiResponseValidator {
  Map<String, dynamic> parseObject(String text) {
    final cleaned = text
        .trim()
        .replaceFirst(RegExp(r'^```(?:json)?\s*', caseSensitive: false), '')
        .replaceFirst(RegExp(r'\s*```$'), '')
        .trim();

    Map<String, dynamic>? tryDecodeMap(String candidate) {
      try {
        final value = jsonDecode(candidate);
        if (value is Map) {
          return Map<String, dynamic>.from(value);
        }
      } on FormatException {
        return null;
      }
      return null;
    }

    final direct = tryDecodeMap(cleaned);
    if (direct != null) return direct;

    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      final sliced = cleaned.substring(start, end + 1);
      final extracted = tryDecodeMap(sliced);
      if (extracted != null) return extracted;
    }

    throw const ParseException('AI response was malformed.');
  }

  NutritionInfo validateNutrition(Map<String, dynamic> map) {
    double number(String key) {
      final value = map[key];
      if (value is num) {
        if (value < 0) throw const ParseException('Negative nutrition value.');
        return value.toDouble();
      }
      return 0;
    }

    var info = NutritionInfo(
      calories: number('calories'),
      proteinG: number('proteinG'),
      carbsG: number('carbsG'),
      fatG: number('fatG'),
      fiberG: number('fiberG'),
      sugarG: number('sugarG'),
      sodiumMg: number('sodiumMg'),
    );
    if (info.calories > 5000) {
      throw const ParseException('Nutrition calories exceed 5000.');
    }
    if (!NutritionCalculator.isCaloriesConsistent(info)) {
      info = info.copyWith(
        calories: NutritionCalculator.caloriesFromMacros(
          info.proteinG,
          info.carbsG,
          info.fatG,
        ),
      );
    }
    return info;
  }

  bool restrictionCompliant({
    required String text,
    required UserProfile profile,
  }) {
    final normalized = text.toLowerCase();
    final forbidden = <String>{
      ...profile.allergies.map((value) => value.toLowerCase()),
      ...profile.restrictions.expand(
            (restriction) => restriction.forbiddenKeywords,
      ),
    };
    return !forbidden.any(
          (keyword) => keyword.isNotEmpty && normalized.contains(keyword),
    );
  }

  bool recipeCompliant(Map<String, dynamic> recipe, UserProfile profile) {
    final ingredients = recipe['ingredients'];
    final text = ingredients is List
        ? ingredients.map((value) => value.toString()).join(' ')
        : '';
    return restrictionCompliant(text: text, profile: profile);
  }

  bool restrictionViolation({
    required String text,
    required List<DietaryRestriction> restrictions,
  }) => restrictions
      .expand((value) => value.forbiddenKeywords)
      .any((keyword) => text.toLowerCase().contains(keyword.toLowerCase()));
}