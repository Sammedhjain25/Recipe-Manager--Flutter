

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/recipe.dart';
import '../providers/recipe_providers.dart';
import 'add_edit_screen.dart';

class DetailScreen extends ConsumerWidget {
  final Recipe recipe;
  const DetailScreen({super.key, required this.recipe});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    final bgColor = isDark ? Colors.black : Colors.grey[100];
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.white70 : Colors.black54;
    final accent = Colors.orange;

    /// Delete recipe with confirmation
    void _deleteRecipe() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Delete Recipe'),
          content: const Text('Are you sure you want to delete this recipe?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );

      if (confirmed ?? false) {
        await ref.read(recipesProvider.notifier).deleteRecipe(recipe.id!);
        Navigator.pop(context);
      }
    }

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        iconTheme: IconThemeData(color: accent),
        title: Text(
          recipe.title,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: accent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditScreen(recipe: recipe),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.delete, color: Colors.redAccent),
            onPressed: _deleteRecipe,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            /// Ingredients Card
            _buildCard(
              title: 'Ingredients',
              content: recipe.ingredients,
              accent: accent,
              bgColor: isDark ? Colors.grey[850]! : Colors.white,
              textColor: textColor,
            ),

            const SizedBox(height: 16),

            /// Steps Card
            _buildCard(
              title: 'Steps',
              content: recipe.steps,
              accent: accent,
              bgColor: isDark ? Colors.grey[850]! : Colors.white,
              textColor: textColor,
            ),
          ],
        ),
      ),
    );
  }

  /// Helper card builder
  Widget _buildCard({
    required String title,
    required String content,
    required Color accent,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: accent,
              )),
          const SizedBox(height: 8),
          Text(content, style: TextStyle(color: textColor)),
        ],
      ),
    );
  }
}





