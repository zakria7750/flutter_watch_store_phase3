import 'package:flutter/foundation.dart';
import '../models/watch_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

enum LoadingState { idle, loading, success, error }

/// Manages product fetching with offline-first strategy:
///
/// 1. Try to fetch from API (Exercise 1)
/// 2. On success → cache response locally (Exercise 3)
/// 3. On failure → load cached data + set isOfflineMode = true (Exercise 3)
/// 4. If no cache exists and offline → show error state
class ProductProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final StorageService _storage = StorageService();

  List<Watch> _products = [];
  LoadingState _state = LoadingState.idle;
  bool _isOfflineMode = false;
  String _errorMessage = '';
  DateTime? _lastFetchTime;

  // ─── Getters ─────────────────────────────────────────────────────────────────
  List<Watch> get products => List.unmodifiable(_products);
  LoadingState get state => _state;
  bool get isLoading => _state == LoadingState.loading;
  bool get isOfflineMode => _isOfflineMode;
  bool get hasError => _state == LoadingState.error;
  String get errorMessage => _errorMessage;
  DateTime? get lastFetchTime => _lastFetchTime;

  List<Watch> get menWatches =>
      _products.where((w) => w.gender == WatchGender.men).toList();

  List<Watch> get womenWatches =>
      _products.where((w) => w.gender == WatchGender.women).toList();

  // ─── Load products (Exercise 1 + 3) ──────────────────────────────────────────
  Future<void> loadProducts() async {
    _state = LoadingState.loading;
    _isOfflineMode = false;
    _errorMessage = '';
    notifyListeners();

    try {
      // Exercise 1: Fetch from real API
      final watches = await _api.fetchAllWatches();
      _products = watches;
      _state = LoadingState.success;

      // Exercise 3: Cache response for offline use
      await _storage.cacheProducts(watches);
      _lastFetchTime = await _storage.getLastFetchTime();
    } catch (e) {
      // Exercise 3: API failed → try loading cached data
      final cached = await _storage.loadCachedProducts();
      if (cached != null && cached.isNotEmpty) {
        _products = cached;
        _state = LoadingState.success;
        _isOfflineMode = true; // Show "Offline mode" banner
        _lastFetchTime = await _storage.getLastFetchTime();
      } else {
        // No cache available and no internet — show error
        _state = LoadingState.error;
        _errorMessage =
            'No internet connection and no cached data available.\nPlease connect to the internet and try again.';
      }
    }

    notifyListeners();
  }

  /// Retry after error
  Future<void> retry() => loadProducts();
}
