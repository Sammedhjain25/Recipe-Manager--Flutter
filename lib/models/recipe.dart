

class Recipe {
  final int? id;
  final String category;
  final String title;
  final String ingredients;
  final String steps;
  final DateTime createdAt;

  Recipe({
    this.id,
    required this.title,
    required this.category,
    required this.ingredients,
    required this.steps,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create a copy of the recipe with updated fields
  Recipe copyWith({
    int? id,
    String? title,
    String? category,
    String? ingredients,
    String? steps,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Create Recipe from Map (from SQLite)
  factory Recipe.fromMap(Map<String, dynamic> map) => Recipe(
        id: map['id'] as int?,
        title: map['title'] as String,
        category: map['category'] as String? ?? 'All',
        ingredients: map['ingredients'] as String,
        steps: map['steps'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  /// Convert Recipe to Map (for SQLite)
  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'ingredients': ingredients,
        'steps': steps,
        'created_at': createdAt.toIso8601String(),
      };
}
