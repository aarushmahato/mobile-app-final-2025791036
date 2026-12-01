import 'package:flutter/material.dart';
import 'package:recipie_explorer_app/widgets/error_view.dart';
import 'package:recipie_explorer_app/widgets/recipe_content.dart';

import 'package:recipie_explorer_app/models/meal.dart';
import 'package:recipie_explorer_app/services/favorites_storage.dart';
import 'package:recipie_explorer_app/services/meal_api.dart';

/// Shows one full recipe and lets the user save or remove it.
class MealDetailScreen extends StatefulWidget {
  const MealDetailScreen({
    super.key,
    required this.meal,
    this.loadDetails = false,
  });

  final Meal meal;
  // Category lists pass a summary. Search and Favorites pass a full meal.
  final bool loadDetails;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Meal? _meal;
  bool _isLoading = false;
  String? _errorMessage;
  final FavoritesStorage _favorites = FavoritesStorage();
  bool? _isFavorite; // null means the saved status has not been read.
  bool _updatingFavorite = false;

  @override
  void initState() {
    super.initState();
    if (widget.loadDetails) {
      _loadMeal();
    } else {
      _meal = widget.meal;
    }
    _updateFavorite();
  }

  Future<void> _updateFavorite({bool toggle = false}) async {
    setState(() {
      _updatingFavorite = true;
    });

    final String mealId = widget.meal.id;
    final bool? isFavorite = _isFavorite;
    bool? savedState = isFavorite;
    String? errorMessage;
    try {
      if (toggle && isFavorite != null) {
        await _favorites.setFavorite(mealId, !isFavorite);
        savedState = !isFavorite;
      } else {
        final List<String> ids = await _favorites.getFavoriteIds();
        savedState = ids.contains(mealId);
      }
    } catch (_) {
      errorMessage = 'Couldn’t update favorites. Tap the heart to try again.';
    }

    if (!mounted) return;
    setState(() {
      _isFavorite = savedState;
      _updatingFavorite = false;
    });
    if (errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  Future<void> _loadMeal() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Meal? meal = await const MealApi().fetchMealById(widget.meal.id);
      if (!mounted) return;
      setState(() {
        _meal = meal;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Couldn’t load this recipe.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meal.name),
        actions: [
          if (_meal != null)
            IconButton(
              onPressed: _updatingFavorite
                  ? null
                  : () => _updateFavorite(toggle: true),
              tooltip: _isFavorite == true
                  ? 'Remove from favorites'
                  : 'Add to favorites',
              icon: Icon(
                _isFavorite == true ? Icons.favorite : Icons.favorite_border,
              ),
            ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading recipe'),
      );
    }
    final String? errorMessage = _errorMessage;
    if (errorMessage != null) {
      return ErrorView(message: errorMessage, onRetry: _loadMeal);
    }
    final Meal? meal = _meal;
    if (meal == null) {
      return const Center(child: Text('Recipe not found.'));
    }

    return RecipeContent(meal: meal);
  }
}
