import 'package:flutter/material.dart';
import 'package:recipie_explorer_app/utilities/constants.dart';
import 'package:recipie_explorer_app/widgets/category_card.dart';
import 'package:recipie_explorer_app/widgets/error_view.dart';

import 'package:recipie_explorer_app/models/category.dart';
import 'package:recipie_explorer_app/screens/meal_list_screen.dart';
import 'package:recipie_explorer_app/services/meal_api.dart';

/// Shows the category grid and opens a meal list when a category is tapped.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Category> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories(); // initState itself cannot be async.
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<Category> categories = await const MealApi().fetchCategories();
      if (!mounted) return; // The screen may close while the request runs.
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Couldn’t load categories.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(kAppName)),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading categories'),
      );
    }

    final String? errorMessage = _errorMessage;
    if (errorMessage != null) {
      return ErrorView(message: errorMessage, onRetry: _loadCategories);
    }
    if (_categories.isEmpty) {
      return const Center(child: Text('No categories found.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 160,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final Category category = _categories[index];
        return CategoryCard(
          category: category,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => MealListScreen(category: category),
              ),
            );
          },
        );
      },
    );
  }
}
