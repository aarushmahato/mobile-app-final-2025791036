/// One meal. The fields are final because the API returns a new meal object.
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.instructions,
    required this.ingredients,
    this.category,
    this.area,
  });

  /// Reads either a short list result or a full recipe from the API.
  factory Meal.fromJson(Map<String, dynamic> json) {
    final List<String> ingredients = [];
    // The first ingredient and its amount are in strIngredient1 and strMeasure1.
    for (int i = 1; i <= 20; i++) {
      final String ingredient =
          (json['strIngredient$i'] as String?)?.trim() ?? '';
      final String amount = (json['strMeasure$i'] as String?)?.trim() ?? '';
      if (ingredient.isNotEmpty) {
        ingredients.add(amount.isEmpty ? ingredient : '$amount $ingredient');
      }
    }
    return Meal(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      imageUrl: json['strMealThumb'] as String?,
      instructions: (json['strInstructions'] as String?)?.trim() ?? '',
      ingredients: List.unmodifiable(ingredients),
      category: (json['strCategory'] as String?)?.trim(),
      area: (json['strArea'] as String?)?.trim(),
    );
  }

  final String id;
  final String name;
  final String? imageUrl;
  final String instructions;
  final List<String> ingredients;
  final String? category;
  final String? area;
}
