

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/recipe_providers.dart';
import '../widgets/recipe_card.dart';
import 'add_edit_screen.dart';

/// Dropdown category state provider
final categoryProvider = StateProvider<String>((ref) => 'All');

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipes = ref.watch(recipesProvider);
    final isDark = ref.watch(themeProvider);

    final selectedCategory = ref.watch(categoryProvider);

    /// Categories
    final categories = [
      'All',
      'Breakfast',
      'Lunch',
      'Dinner',
      'Snacks',
      'Dessert',
    ];

    /// Filter recipes
    final filteredRecipes = selectedCategory == 'All'
        ? recipes
        : recipes
            .where((recipe) => recipe.category == selectedCategory)
            .toList();

    /// Theme
    final bgColor = isDark ? Colors.black : Colors.grey[100];
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.white70 : Colors.black87;
    final accent = Colors.orange;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Welcome Sammedh',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w300,
                      color: accent,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                        isDark ? Icons.light_mode : Icons.dark_mode,
                        color: accent),
                    onPressed: () {
                      ref.read(themeProvider.notifier).state = !isDark;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// Title
              Text(
                'COOK IT, KEEP IT',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
              Text(
                'Recipe Manager',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: accent,
                ),
              ),

              const SizedBox(height: 8),
              Text('Save your recipe',
                  style: TextStyle(fontSize: 14, color: subtitleColor)),

              const SizedBox(height: 20),

              /// Category Dropdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[850] : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withOpacity(0.6)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.category, color: Colors.orange),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedCategory,
                          isExpanded: true,
                          dropdownColor:
                              isDark ? Colors.grey[850] : Colors.white,
                          icon: Icon(Icons.keyboard_arrow_down, color: accent),
                          items: categories.map((category) {
                            return DropdownMenuItem<String>(
                              value: category,
                              child: Text(category,
                                  style: TextStyle(color: textColor)),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              ref.read(categoryProvider.notifier).state = value;
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// Recipes or Empty
              Expanded(
                child: filteredRecipes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.soup_kitchen_outlined,
                                size: 80, color: accent),
                            const SizedBox(height: 16),
                            Text('No Recipes Found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: subtitleColor,
                                )),
                          ],
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 600;
                          final crossAxisCount = isWide ? 2 : 1;

                          return GridView.builder(
                            padding: const EdgeInsets.only(top: 8),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            itemCount: filteredRecipes.length,
                            itemBuilder: (context, index) {
                              final recipe = filteredRecipes[index];
                              return Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.grey[850]
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: accent.withOpacity(0.6)),
                                ),
                                padding: const EdgeInsets.all(8),
                                child: RecipeCard(recipe: recipe),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),

      /// Floating '+' Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: accent,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditScreen()),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
