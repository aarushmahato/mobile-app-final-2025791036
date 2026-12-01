import 'package:flutter/material.dart';
import 'package:recipie_explorer_app/models/meal.dart';

/// The recipe photo, ingredients and cooking steps.
class RecipeContent extends StatelessWidget {
  const RecipeContent({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final TextStyle? heading = Theme.of(context).textTheme.titleLarge;
    final String? imageUrl = meal.imageUrl;
    final String? category = meal.category;
    final String? area = meal.area;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (imageUrl != null && imageUrl.isNotEmpty)
          Image.network(
            imageUrl,
            height: 220,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        if (category != null && category.isNotEmpty)
          Text('Category: $category'),
        if (area != null && area.isNotEmpty) Text('Cuisine: $area'),
        if (meal.ingredients.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Ingredients', style: heading),
          for (final String ingredient in meal.ingredients)
            Text('• $ingredient'),
        ],
        const SizedBox(height: 16),
        Text('Instructions', style: heading),
        Text(
          meal.instructions.isEmpty
              ? 'No cooking instructions are available.'
              : meal.instructions,
        ),
      ],
    );
  }
}
