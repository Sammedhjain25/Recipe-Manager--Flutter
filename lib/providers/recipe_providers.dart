

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/recipe.dart';
import '../data/database_helper.dart';

/// Database helper provider
final dbHelperProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper.instance);

/// Recipes StateNotifier: manages recipe list and syncs with SQLite
class RecipesNotifier extends StateNotifier<List<Recipe>> {
  final DatabaseHelper db;

  RecipesNotifier(this.db) : super([]) {
    loadAll();
  }

  /// Load all recipes from database
  Future<void> loadAll() async {
    state = await db.getAllRecipes();
  }

  /// Add a new recipe
  Future<void> addRecipe(Recipe recipe) async {
    await db.insertRecipe(recipe);
    await loadAll();
  }

  /// Update an existing recipe
  Future<void> updateRecipe(Recipe recipe) async {
    await db.updateRecipe(recipe);
    await loadAll();
  }

  /// Delete a recipe
  Future<void> deleteRecipe(int id) async {
    await db.deleteRecipe(id);
    await loadAll();
  }
}

/// StateNotifierProvider for recipes
final recipesProvider = StateNotifierProvider<RecipesNotifier, List<Recipe>>(
  (ref) => RecipesNotifier(ref.watch(dbHelperProvider)),
);

/// Theme provider for light/dark toggle
/// false = light theme, true = dark theme
final themeProvider = StateProvider<bool>((ref) => false);
