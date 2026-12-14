import '../../meals/domain/meal.dart';
import '../../profile/domain/user_profile.dart';

String buildInsightPrompt({
  required List<Meal> recentMeals,
  required UserProfile profile,
}) =>
    '''
Using the last 7 days of meal summaries, produce at most 2 actionable sentences.
Meal count: ${recentMeals.length}.
Restrictions: ${profile.restrictions.map((value) => value.name).join(', ')}.
Avoid diagnosis and include a kind, general-guidance tone.
''';
