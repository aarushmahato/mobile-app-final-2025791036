import 'package:flutter/material.dart';
import 'package:recipie_explorer_app/widgets/error_view.dart';

import 'package:recipie_explorer_app/models/meal.dart';
import 'package:recipie_explorer_app/screens/meal_detail_screen.dart';
import 'package:recipie_explorer_app/services/meal_api.dart';
import 'package:recipie_explorer_app/utilities/constants.dart';

/// Reads a meal name from the search box and shows matching recipes.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _query = TextEditingController();
  List<Meal> _meals = [];
  String _lastQuery = '';
  bool _isLoading = false;
  String? _errorMessage;
  int _searchNumber = 0;

  void _submitSearch() {
    _search(_query.text);
  }

  Future<void> _search(String input) async {
    final String query = input.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    _searchNumber++;
    final int searchNumber = _searchNumber;
    setState(() {
      _lastQuery = query;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<Meal> meals = await const MealApi().searchByName(query);
      // An older search may finish after the newest one.
      if (!mounted || searchNumber != _searchNumber) return;
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || searchNumber != _searchNumber) return;
      setState(() {
        _errorMessage = 'Couldn’t load recipes.';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _query.dispose(); // Free the controller when the screen closes.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _query,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _submitSearch(),
                decoration: InputDecoration(
                  labelText: 'Search recipes by name',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: 'Search',
                    onPressed: _submitSearch,
                    icon: const Icon(Icons.search),
                  ),
                ),
              ),
            ),
            Expanded(child: _buildResults()),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_lastQuery.isEmpty) {
      return const Center(child: Text('Welcome to $kAppName!'));
    }
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final String? errorMessage = _errorMessage;
    if (errorMessage != null) {
      return ErrorView(
        message: errorMessage,
        buttonText: 'Try again',
        onRetry: () => _search(_lastQuery),
      );
    }
    if (_meals.isEmpty) {
      return const Center(child: Text('No matching recipes found.'));
    }

    return ListView.builder(
      itemCount: _meals.length,
      itemBuilder: (context, index) {
        final Meal meal = _meals[index];
        return ListTile(
          title: Text(meal.name),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (context) => MealDetailScreen(meal: meal),
              ),
            );
          },
        );
      },
    );
  }
}
