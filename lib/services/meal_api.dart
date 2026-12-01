import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:recipie_explorer_app/models/category.dart';
import 'package:recipie_explorer_app/models/meal.dart';

/// Sends requests to TheMealDB and turns the JSON into Dart objects.
class MealApi {
  const MealApi();

  static const String _host = 'www.themealdb.com';
  static const String _basePath = '/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final Uri url = Uri.https(_host, '$_basePath/categories.php');
    final Map<String, dynamic> data = await _fetchJson(url);
    final List<dynamic> items = data['categories'] as List<dynamic>;
    final List<Category> categories = [];
    for (final item in items) {
      categories.add(Category.fromJson(item as Map<String, dynamic>));
    }
    return categories;
  }

  Future<List<Meal>> searchByName(String query) async {
    final String name = query.trim();
    if (name.isEmpty) return const [];

    final Uri url = Uri.https(_host, '$_basePath/search.php', {'s': name});
    return _fetchMeals(url);
  }

  Future<List<Meal>> fetchMealsByCategory(String category) {
    final Uri url = Uri.https(_host, '$_basePath/filter.php', {'c': category});
    return _fetchMeals(url);
  }

  Future<Meal?> fetchMealById(String id) async {
    final Uri url = Uri.https(_host, '$_basePath/lookup.php', {'i': id});
    final List<Meal> meals = await _fetchMeals(url);
    if (meals.isEmpty) return null;
    return meals.first;
  }

  Future<List<Meal>> _fetchMeals(Uri url) async {
    final Map<String, dynamic> data = await _fetchJson(url);
    // TheMealDB sends null when there are no matching meals.
    final List<dynamic>? items = data['meals'] as List<dynamic>?;
    if (items == null) return const [];

    final List<Meal> meals = [];
    for (final item in items) {
      meals.add(Meal.fromJson(item as Map<String, dynamic>));
    }
    return meals;
  }

  /// Waits for the server, checks the status, then decodes the response once.
  Future<Map<String, dynamic>> _fetchJson(Uri url) async {
    final http.Client client = http.Client();
    try {
      final http.Response response = await client
          .get(url)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw http.ClientException(
          'TheMealDB returned ${response.statusCode}',
          url,
        );
      }

      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } finally {
      client.close();
    }
  }
}
