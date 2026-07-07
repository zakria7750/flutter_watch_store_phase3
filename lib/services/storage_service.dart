import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/watch_model.dart';

/// Handles all local persistence using SharedPreferences.
///
/// Keys:
///   'cached_products'  — JSON string of the last successful API response
///   'favorites'        — JSON string of favorited watches (id, title, brand, price, thumbnail)
///   'last_fetch_time'  — ISO timestamp of the last successful fetch
class StorageService {
  static const String _cachedProductsKey = 'cached_products';
  static const String _favoritesKey = 'favorites';
  static const String _lastFetchKey = 'last_fetch_time';

  // ─── Product cache (offline support) ────────────────────────────────────────

  /// Save the full product list to local storage after a successful API fetch.
  Future<void> cacheProducts(List<Watch> watches) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = watches.map((w) => w.toJson()).toList();
    await prefs.setString(_cachedProductsKey, jsonEncode(jsonList));
    await prefs.setString(
        _lastFetchKey, DateTime.now().toIso8601String());
  }

  /// Load previously cached products. Returns null if no cache exists.
  Future<List<Watch>?> loadCachedProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cachedProductsKey);
      if (raw == null || raw.isEmpty) return null;
      final List<dynamic> jsonList = jsonDecode(raw) as List<dynamic>;
      return jsonList
          .map((e) => Watch.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  /// Returns the last fetch timestamp, or null if never fetched.
  Future<DateTime?> getLastFetchTime() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastFetchKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  // ─── Favorites persistence (Exercise 2) ─────────────────────────────────────

  /// Persist the current favorites list to local storage.
  /// Stores only: id, title, brand, price, thumbnail, discountPercentage,
  /// description, images, category, rating, stock (full Watch.toJson()).
  Future<void> saveFavorites(List<Watch> favorites) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = favorites.map((w) => w.toJson()).toList();
      await prefs.setString(_favoritesKey, jsonEncode(jsonList));
    } catch (_) {
      // Silent fail — favorites are best-effort persistent
    }
  }

  /// Load favorites from local storage on app startup.
  /// Returns an empty list if file not found or parse error.
  Future<List<Watch>> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_favoritesKey);
      if (raw == null || raw.isEmpty) return [];
      final List<dynamic> jsonList = jsonDecode(raw) as List<dynamic>;
      return jsonList
          .map((e) => Watch.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // Handle file not found or parse errors gracefully
    }
  }
}
