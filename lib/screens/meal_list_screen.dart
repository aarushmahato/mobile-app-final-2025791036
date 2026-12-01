import 'package:flutter/material.dart';
import 'package:recipie_explorer_app/widgets/error_view.dart';

import 'package:recipie_explorer_app/models/category.dart';
import 'package:recipie_explorer_app/models/meal.dart';
import 'package:recipie_explorer_app/screens/meal_detail_screen.dart';
import 'package:recipie_explorer_app/services/meal_api.dart';
import 'package:recipie_explorer_app/widgets/meal_card.dart';

/// Shows the thumbnail and name of each meal in one category.
class MealListScreen extends StatefulWidget {
  const MealListScreen({super.key, required this.category});

  final Category category;

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<Meal> meals = await const MealApi().fetchMealsByCategory(
        widget.category.name,
      );
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Couldn’t load meals.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading meals'),
      );
    }
    final String? errorMessage = _errorMessage;
    if (errorMessage != null) {
      return ErrorView(message: errorMessage, onRetry: _loadMeals);
    }
    if (_meals.isEmpty) {
      return const Center(child: Text('No meals found in this category.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: _meals.length,
      itemBuilder: (context, index) {
        final Meal meal = _meals[index];
        return MealCard(
          key: ValueKey(meal.id),
          meal: meal,
          onTap: () {
            // The category endpoint only gives us the meal summary.
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) =>
                    MealDetailScreen(meal: meal, loadDetails: true),
              ),
            );
          },
        );
      },
    );
  }
}
