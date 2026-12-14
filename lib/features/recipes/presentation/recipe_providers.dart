import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../data/local_recipe_repository.dart';
import '../domain/recipe.dart';
import '../domain/recipe_repository.dart';

final recipeRepositoryProvider = Provider<RecipeRepository?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return LocalRecipeRepository(uid: uid);
});

final savedRecipesProvider = StreamProvider.autoDispose<List<Recipe>>((ref) {
  final repository = ref.watch(recipeRepositoryProvider);
  if (repository == null) return const Stream.empty();
  return repository.watchSaved();
});
