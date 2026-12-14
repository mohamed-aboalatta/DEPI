import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/recipe.dart';
import '../domain/recipe_repository.dart';

/// SharedPreferences-backed local saved-recipe repository.
class LocalRecipeRepository implements RecipeRepository {
  LocalRecipeRepository({required this.uid}) {
    _load();
  }

  final String uid;
  final StreamController<List<Recipe>> _controller =
      StreamController<List<Recipe>>.broadcast();
  List<Recipe> _recipes = [];

  String get _key => 'nutrivision.$uid.recipes';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _recipes = list
          .whereType<Map<String, dynamic>>()
          .map((map) => Recipe.fromMap(map['id'] as String, map))
          .toList();
    }
    _controller.add(_recipes);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(
        _recipes.map((recipe) {
          final map = recipe.toMap();
          map['id'] = recipe.id;
          return map;
        }).toList(),
      ),
    );
    _controller.add(List<Recipe>.from(_recipes));
  }

  @override
  Stream<List<Recipe>> watchSaved() => _controller.stream;

  @override
  Future<void> save(Recipe recipe) async {
    final saved = recipe.copyWith(isFavorite: true);
    _recipes = [saved, ..._recipes.where((item) => item.id != saved.id)];
    await _save();
  }

  @override
  Future<void> remove(String id) async {
    _recipes = _recipes.where((recipe) => recipe.id != id).toList();
    await _save();
  }
}
