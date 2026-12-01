import 'package:flutter/material.dart';
import 'package:recipie_explorer_app/widgets/error_view.dart';

import 'package:recipie_explorer_app/models/meal.dart';
import 'package:recipie_explorer_app/screens/meal_detail_screen.dart';
import 'package:recipie_explorer_app/services/favorites_storage.dart';
import 'package:recipie_explorer_app/services/meal_api.dart';
import 'package:recipie_explorer_app/widgets/meal_card.dart';

/// Reads the saved meal IDs on the device and shows their recipes.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasSavedIds = false;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<String> ids = await FavoritesStorage().getFavoriteIds();
      final List<Meal> meals = [];
      // The phone stores IDs. The API supplies the recipe for each ID.
      for (final String id in ids) {
        if (!mounted) return;
        final Meal? meal = await const MealApi().fetchMealById(id);
        if (meal != null) {
          meals.add(meal);
        }
      }
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _hasSavedIds = ids.isNotEmpty;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Couldn’t load favorites.';
        _isLoading = false;
      });
    }
  }

  Future<void> _openRecipe(Meal meal) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => MealDetailScreen(meal: meal),
      ),
    );

    // The user may have removed this meal while reading the recipe.
    if (!mounted) return;
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading favorites'),
      );
    }
    final String? errorMessage = _errorMessage;
    if (errorMessage != null) {
      return ErrorView(message: errorMessage, onRetry: _loadFavorites);
    }
    if (_meals.isEmpty) {
      if (_hasSavedIds) {
        return const Center(child: Text('Your saved recipes are unavailable.'));
      }
      return const Center(
        child: Text('No favorites yet. Tap the heart on a recipe to save it.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _meals.length,
      itemBuilder: (context, index) {
        final Meal meal = _meals[index];
        return MealCard(
          key: ValueKey(meal.id),
          meal: meal,
          onTap: () => _openRecipe(meal),
        );
      },
    );
  }
}
