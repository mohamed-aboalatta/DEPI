import 'package:flutter_test/flutter_test.dart';
import 'package:nutri_vision/core/errors/app_exception.dart';
import 'package:nutri_vision/features/ai/data/ai_response_validator.dart';
import 'package:nutri_vision/features/profile/domain/dietary_restriction.dart';
import 'package:nutri_vision/features/profile/domain/user_profile.dart';

void main() {
  final validator = AiResponseValidator();

  test('parses fenced JSON', () {
    final result = validator.parseObject('```json\n{"healthScore":8}\n```');
    expect(result['healthScore'], 8);
  });

  test('malformed JSON throws ParseException', () {
    expect(() => validator.parseObject('{bad'), throwsA(isA<ParseException>()));
  });

  test('negative nutrition is rejected', () {
    expect(
      () => validator.validateNutrition({'calories': -1}),
      throwsA(isA<ParseException>()),
    );
  });

  test('restriction guard blocks peanut and vegan violations', () {
    final profile = UserProfile(
      uid: 'u1',
      displayName: 'Mona',
      restrictions: const [
        DietaryRestriction.vegan,
        DietaryRestriction.nutFree,
      ],
      allergies: const ['peanuts'],
      calorieGoal: 2000,
      proteinGoalG: 100,
      carbsGoalG: 250,
      fatGoalG: 67,
      createdAt: DateTime(2026),
    );
    expect(
      validator.restrictionCompliant(
        text: 'chickpeas, tomato, brown rice',
        profile: profile,
      ),
      isTrue,
    );
    expect(
      validator.restrictionCompliant(
        text: 'peanut butter bowl',
        profile: profile,
      ),
      isFalse,
    );
  });
}
