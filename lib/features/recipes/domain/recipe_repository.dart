import 'recipe.dart';

abstract interface class RecipeRepository {
  Stream<List<Recipe>> watchSaved();
  Future<void> save(Recipe recipe);
  Future<void> remove(String id);
}
