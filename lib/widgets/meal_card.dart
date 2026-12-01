import 'package:flutter/material.dart';

import 'package:recipie_explorer_app/models/meal.dart';

/// A row with a meal thumbnail and name. It can open a recipe when tapped.
class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal, this.onTap});

  final Meal meal;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String? imageUrl = meal.imageUrl;
    const placeholder = Icon(Icons.restaurant);
    Widget thumbnail = placeholder;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      thumbnail = ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (context, error, stackTrace) => placeholder,
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: SizedBox.square(dimension: 48, child: thumbnail),
        title: Text(meal.name),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
