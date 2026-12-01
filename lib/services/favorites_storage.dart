import 'package:shared_preferences/shared_preferences.dart';

/// Saves meal IDs on the device so favorites survive an app restart.
class FavoritesStorage {
  static const String _key = 'favoriteMealIds';
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<List<String>> getFavoriteIds() async {
    final List<String>? ids = await _preferences.getStringList(_key);
    return ids ?? [];
  }

  Future<void> setFavorite(String mealId, bool isFavorite) async {
    final Set<String> ids = (await getFavoriteIds())
        .toSet(); // A Set avoids duplicates.
    if (isFavorite) {
      ids.add(mealId);
    } else {
      ids.remove(mealId);
    }
    await _preferences.setStringList(_key, ids.toList());
  }
}
