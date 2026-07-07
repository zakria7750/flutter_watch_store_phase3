# Watch Haven — API Integration + Local Persistence + Offline Support
| البيانات | التفاصيل |
|----------|----------|
| الاسم |زكريا احمد سالم محمد |
| التخصص | تقنيه معلومات (ناقل من خطه قديم) |
|رابط الجيت هاب |https://github.com/zakria7750/flutter_watch_store_phase3.git |
|رابط الموقع |https://darling-cannoli-f63f56.netlify.app/ |
> **Phase 3** — Real API Data · Favorites Persistence · Offline-First

---

## Overview

Phase 3 replaces all hardcoded mock data with **real product data fetched from the internet** via the dummyjson.com public API. It introduces local JSON persistence for favorites (survives app restarts) and a full offline-first caching strategy (the app works without internet after the first launch).

---

## Exercises Covered

### Exercise 1 — Fetch Products from API

| Requirement | Status | Implementation |
|---|---|---|
| Make a GET request to fetch products | Done | `ApiService.fetchAllWatches()` |
| Parse JSON into a Product model | Done | `Watch.fromJson(Map<String, dynamic>)` |
| Display products in the Home screen | Done | `HomeScreen` → `WatchCard` |
| Replace existing mock data | Done | No more `watches_data.dart` — data comes from API |
| Show a loading indicator while fetching | Done | `LoadingShimmer` widget (animated pulsing cards) |

**API Endpoints Used:**
```
GET https://dummyjson.com/products/category/mens-watches
GET https://dummyjson.com/products/category/womens-watches
```

Both requests run in parallel via `Future.wait([...])` and are merged into one list.

---

### Exercise 2 — Save Favorites Locally

| Requirement | Status | Implementation |
|---|---|---|
| When user adds/removes favorite → update JSON | Done | `FavoritesProvider.toggleFavorite()` → `StorageService.saveFavorites()` |
| Store id, name, price, thumbnail | Done | Full `Watch.toJson()` stored (superset) |
| On app start → load favorites from file | Done | `FavoritesProvider.init()` called in `main()` before `runApp` |
| Sync UI with loaded data | Done | `Consumer<FavoritesProvider>` rebuilds on load |
| Handle file errors gracefully | Done | `try/catch` in `StorageService.loadFavorites()` returns `[]` on error |

**Persistence flow:**
```
App Start
  └── FavoritesProvider.init()
       └── StorageService.loadFavorites()
            ├── SharedPreferences.getString('favorites')
            ├── jsonDecode → List<Watch>
            └── Returns [] if not found (first launch)

User taps heart
  └── FavoritesProvider.toggleFavorite(watch)
       ├── Updates in-memory list
       ├── notifyListeners() → UI updates instantly
       └── StorageService.saveFavorites(favorites)
            └── jsonEncode → SharedPreferences.setString('favorites', ...)
```

---

### Exercise 3 — Offline Support (Bonus)

| Requirement | Status | Implementation |
|---|---|---|
| If API fails → load last saved products | Done | `ProductProvider.loadProducts()` catch block |
| Show "Offline mode" message | Done | `OfflineBanner` widget (orange bar with last-cached time) |
| Cache API response after successful fetch | Done | `StorageService.cacheProducts()` after every successful API call |

**Offline-first strategy:**
```
STATE 1: ONLINE
  App opens → ProductProvider.loadProducts()
    └── ApiService.fetchAllWatches() ← HTTP GET
         ├── Success → show products in UI
         └── StorageService.cacheProducts() ← save to SharedPreferences

STATE 2: OFFLINE
  App opens → ProductProvider.loadProducts()
    └── ApiService.fetchAllWatches() ← throws exception
         └── StorageService.loadCachedProducts()
              ├── Cache found → show products + OfflineBanner
              └── No cache → show error state + Retry button
```

---

## Architecture

```
main.dart
  ├── await FavoritesProvider.init()   ← Exercise 2: load favorites before first frame
  └── MultiProvider
       ├── ProductProvider            ← Exercise 1 + 3: API fetch + cache
       ├── CartProvider               ← in-memory cart (not persisted)
       └── FavoritesProvider          ← Exercise 2: persistent favorites

services/
  ├── ApiService          → HTTP GET from dummyjson.com
  └── StorageService      → SharedPreferences read/write for products cache + favorites

providers/
  ├── ProductProvider     → LoadingState enum: idle | loading | success | error
  ├── FavoritesProvider   → async init() + toggleFavorite() with immediate persistence
  └── CartProvider        → same as Phase 2

widgets/
  ├── LoadingShimmer      → animated skeleton cards during API fetch
  ├── OfflineBanner       → orange bar shown when running from cache
  ├── WatchCard           → Image.network() with fallback for real API thumbnails
  └── CartItemTile        → same as Phase 2
```

---

## Project Structure

```
flutter_watch_store_phase3/
├── lib/
│   ├── main.dart                        # async main: pre-load favorites, MultiProvider
│   ├── models/
│   │   └── watch_model.dart             # fromJson() + toJson() for API + persistence
│   ├── services/
│   │   ├── api_service.dart             # HTTP GET × 2 (men + women) via Future.wait
│   │   └── storage_service.dart         # SharedPreferences: cache + favorites JSON
│   ├── providers/
│   │   ├── product_provider.dart        # LoadingState, offline mode, retry
│   │   ├── cart_provider.dart           # in-memory cart
│   │   └── favorites_provider.dart      # async init, persistent toggle
│   ├── screens/
│   │   ├── home_screen.dart             # triggers loadProducts, shows shimmer/offline/list
│   │   ├── categories_screen.dart       # filters live API data
│   │   ├── favorites_screen.dart        # reads from FavoritesProvider (persisted)
│   │   ├── cart_screen.dart             # same as Phase 2
│   │   └── detail_screen.dart           # real thumbnails, live API fields
│   └── widgets/
│       ├── loading_shimmer.dart         # animated skeleton loading cards
│       ├── offline_banner.dart          # "Offline mode · cached Xm ago"
│       ├── watch_card.dart              # Image.network + fallback
│       └── cart_item_tile.dart          # Image.network + fallback
├── android/
│   └── app/src/main/AndroidManifest.xml  ← INTERNET + ACCESS_NETWORK_STATE permissions
├── ios/
│   └── Runner/Info.plist                 ← NSAllowsArbitraryLoads for HTTP
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

---

## Key Code Patterns

### JSON Parsing (Exercise 1)
```dart
// Watch.fromJson — maps dummyjson response
factory Watch.fromJson(Map<String, dynamic> json) {
  final category = json['category'] as String? ?? '';
  return Watch(
    id: (json['id'] as num).toInt(),
    title: json['title'] as String? ?? '',
    price: (json['price'] as num?)?.toDouble() ?? 0.0,
    gender: category.contains('womens') ? WatchGender.women : WatchGender.men,
    // ...
  );
}
```

### Favorites Persistence (Exercise 2)
```dart
// On app start — before runApp
final favoritesProvider = FavoritesProvider();
await favoritesProvider.init(); // loads from SharedPreferences

// On toggle — immediate write
Future<bool> toggleFavorite(Watch watch) async {
  _favorites.add(watch);          // update in-memory
  notifyListeners();              // instant UI update
  await _storage.saveFavorites(_favorites); // persist to JSON
  return true;
}
```

### Offline Caching (Exercise 3)
```dart
Future<void> loadProducts() async {
  try {
    final watches = await _api.fetchAllWatches(); // Try API
    _products = watches;
    _state = LoadingState.success;
    await _storage.cacheProducts(watches);        // Cache for offline use
  } catch (e) {
    final cached = await _storage.loadCachedProducts(); // Fallback
    if (cached != null) {
      _products = cached;
      _isOfflineMode = true;  // Show OfflineBanner
      _state = LoadingState.success;
    } else {
      _state = LoadingState.error; // No cache + no internet
    }
  }
}
```

---

## What Changed from Phase 2

| Feature | Phase 2 | Phase 3 |
|---------|---------|---------|
| Data source | Hardcoded Dart objects | Real API (dummyjson.com) |
| Product images | Brand initial letter placeholder | `Image.network()` with fallback |
| Product count | 12 fixed watches | Dynamic (API returns ~10+ per gender) |
| Favorites storage | In-memory (lost on restart) | JSON via SharedPreferences (persisted) |
| Loading state | Instant (mock data) | Async with shimmer animation |
| Offline support | None | Full offline-first with OfflineBanner |
| Error handling | None | Retry button + graceful fallback |
| Favorites init | Sync | Async (awaited before `runApp`) |

---

## Setup & Run

```bash
cd flutter_watch_store_phase3
flutter pub get
flutter run
```

**Internet permission** is already configured in `AndroidManifest.xml` and `Info.plist`.

---

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `provider` | ^6.1.2 | State management (ChangeNotifier) |
| `http` | ^1.2.2 | HTTP GET requests to dummyjson.com |
| `shared_preferences` | ^2.3.2 | Local JSON storage for products cache + favorites |
| `google_fonts` | ^6.2.1 | Playfair Display + Inter typography |

---

## API Reference

**Base URL:** `https://dummyjson.com/products/category/`

| Endpoint | Returns |
|----------|---------|
| `/mens-watches` | Men's watches JSON array |
| `/womens-watches` | Women's watches JSON array |

**Sample response:**
```json
{
  "products": [
    {
      "id": 1,
      "title": "Rolex Submariner",
      "brand": "Rolex",
      "price": 799.99,
      "discountPercentage": 7.46,
      "description": "...",
      "thumbnail": "https://cdn.dummyjson.com/...",
      "images": ["..."],
      "category": "mens-watches",
      "rating": 4.69,
      "stock": 94
    }
  ]
}
```
##  لقطات الشاشة

| الشاشة | الصورة |
| :--- | :--- |
| **Home** | ![Home](screenshots/Home.jpg) |
| **Men** | ![Men](screenshots/Men.jpg) |
| **Women** | ![Women](screenshots/Women.jpg) |
| **Details** | ![Details](screenshots/Details.jpg) |
| **Categories** | ![Categories](screenshots/Categories.jpg) |
| **Favourites** | ![Favourites](screenshots/Favourites.jpg) |
| **Cart** | ![Cart](screenshots/Cart.jpg) |
| **Pay** | ![Pay](screenshots/Pay.jpg) |
