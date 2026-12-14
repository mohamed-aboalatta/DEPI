import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/domain/ai_models.dart';
import '../../ai/presentation/ai_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/recipe.dart';
import 'recipe_providers.dart';

class RecipeController extends AsyncNotifier<List<Recipe>> {
  @override
  Future<List<Recipe>> build() async => const [];

  Future<void> generate(RecipeRequest request) async {
    state = const AsyncLoading();
    try {
      final profile = await ref.read(profileProvider.future);
      if (profile == null) throw StateError('Profile is required.');
      final recipes = await ref
          .read(aiServiceProvider)
          .generateRecipes(request, profile);
      state = AsyncData(recipes);
    } on Object catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  Future<void> save(Recipe recipe) async {
    await ref.read(recipeRepositoryProvider)?.save(recipe);
  }
}
