

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/recipe.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _db;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('recipes.db');
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    Directory docDir = await getApplicationDocumentsDirectory();
    final path = join(docDir.path, fileName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Create DB for fresh install
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recipes(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        ingredients TEXT NOT NULL,
        steps TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  /// Upgrade DB from older version
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Ensure category exists in old databases
      await db.execute(
          'ALTER TABLE recipes ADD COLUMN category TEXT DEFAULT "All"');
    }
  }

  /// Get all recipes (sorted by newest first)
  Future<List<Recipe>> getAllRecipes() async {
    final db = await instance.database;
    final res = await db.query('recipes', orderBy: 'created_at DESC');
    return res.map((e) => Recipe.fromMap(e)).toList();
  }

  /// Insert a new recipe
  Future<Recipe> insertRecipe(Recipe r) async {
    final db = await instance.database;
    final id = await db.insert('recipes', r.toMap());
    return r.copyWith(id: id);
  }

  /// Update an existing recipe
  Future<int> updateRecipe(Recipe r) async {
    final db = await instance.database;
    return db.update('recipes', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
  }

  /// Delete a recipe
  Future<int> deleteRecipe(int id) async {
    final db = await instance.database;
    return db.delete('recipes', where: 'id = ?', whereArgs: [id]);
  }

  /// Close database
  Future close() async {
    final db = await instance.database;
    await db.close();
  }
}
