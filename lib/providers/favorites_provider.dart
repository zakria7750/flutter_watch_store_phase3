import 'package:flutter/foundation.dart';
import '../models/watch_model.dart';
import '../services/storage_service.dart';

/// Manages favorites with full persistence (Exercise 2).
///
/// - On app start: loads favorites from SharedPreferences JSON file
/// - On toggle: updates in-memory list AND persists to storage immediately
/// - Handles "file not found" gracefully (returns empty list on first launch)
class FavoritesProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final List<Watch> _favorites = [];
  bool _isInitialized = false;

  List<Watch> get favorites => List.unmodifiable(_favorites);
  int get count => _favorites.length;
  bool get isInitialized => _isInitialized;

  bool isFavorite(int watchId) =>
      _favorites.any((w) => w.id == watchId);

  // ─── Load favorites from local storage on app start ──────────────────────────
  Future<void> init() async {
    if (_isInitialized) return;
    final saved = await _storage.loadFavorites(); // Gracefully returns [] if not found
    _favorites.clear();
    _favorites.addAll(saved);
    _isInitialized = true;
    notifyListeners();
  }

  // ─── Toggle favorite and persist immediately ──────────────────────────────────
  Future<bool> toggleFavorite(Watch watch) async {
    final index = _favorites.indexWhere((w) => w.id == watch.id);
    if (index >= 0) {
      _favorites.removeAt(index);
      notifyListeners();
      await _storage.saveFavorites(_favorites); // persist to JSON file
      return false; // removed
    } else {
      _favorites.add(watch);
      notifyListeners();
      await _storage.saveFavorites(_favorites); // persist to JSON file
      return true; // added
    }
  }

  Future<void> removeFromFavorites(int watchId) async {
    _favorites.removeWhere((w) => w.id == watchId);
    notifyListeners();
    await _storage.saveFavorites(_favorites);
  }
}
