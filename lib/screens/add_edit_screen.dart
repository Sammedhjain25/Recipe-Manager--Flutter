

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/recipe.dart';
import '../providers/recipe_providers.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  final Recipe? recipe;
  const AddEditScreen({super.key, this.recipe});

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _ingredientsController;
  late TextEditingController _stepsController;
  String? _selectedCategory;

  final List<String> categories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snacks',
    'Dessert',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.recipe?.title ?? '');
    _ingredientsController =
        TextEditingController(text: widget.recipe?.ingredients ?? '');
    _stepsController = TextEditingController(text: widget.recipe?.steps ?? '');
    _selectedCategory = widget.recipe?.category ?? categories.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _ingredientsController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  void _saveRecipe() async {
    if (_formKey.currentState!.validate()) {
      final newRecipe = Recipe(
        id: widget.recipe?.id,
        title: _titleController.text,
        category: _selectedCategory!,
        ingredients: _ingredientsController.text,
        steps: _stepsController.text,
      );

      final recipesNotifier = ref.read(recipesProvider.notifier);

      if (widget.recipe == null) {
        await recipesNotifier.addRecipe(newRecipe);
      } else {
        await recipesNotifier.updateRecipe(newRecipe);
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.recipe != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Recipe' : 'Add Recipe'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// Title Field
              _buildCardField(
                controller: _titleController,
                label: 'Title',
                validatorMessage: 'Enter title',
                maxLines: 1,
              ),

              /// Category Dropdown
              Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      labelStyle: TextStyle(color: Colors.orange),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.orange),
                      ),
                      border: InputBorder.none,
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value;
                      });
                    },
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Select category' : null,
                  ),
                ),
              ),

              /// Ingredients Field
              _buildCardField(
                controller: _ingredientsController,
                label: 'Ingredients',
                validatorMessage: 'Enter ingredients',
                maxLines: 4,
              ),

              /// Steps Field
              _buildCardField(
                controller: _stepsController,
                label: 'Steps',
                validatorMessage: 'Enter steps',
                maxLines: 6,
              ),

              const SizedBox(height: 24),

              /// Save/Update Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  textStyle: const TextStyle(fontSize: 16),
                ),
                onPressed: _saveRecipe,
                child: Text(isEditing ? 'Update' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper method to build a card field
  Widget _buildCardField({
    required TextEditingController controller,
    required String label,
    required String validatorMessage,
    int maxLines = 1,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: Colors.orange),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.orange),
            ),
            border: InputBorder.none,
          ),
          maxLines: maxLines,
          validator: (v) => v == null || v.isEmpty ? validatorMessage : null,
        ),
      ),
    );
  }
}
