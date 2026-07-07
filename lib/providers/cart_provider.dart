import 'package:flutter/foundation.dart';
import '../models/watch_model.dart';

class CartItem {
  final Watch watch;
  int quantity;

  CartItem({required this.watch, this.quantity = 1});

  double get subtotal => watch.price * quantity;
}

/// Cart state — in-memory only (not persisted across sessions).
class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => Map.unmodifiable(_items);
  int get itemCount => _items.length;
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);
  String get totalPriceFormatted => '\$${totalPrice.toStringAsFixed(2)}';
  bool isInCart(int watchId) => _items.containsKey(watchId);
  int quantityOf(int watchId) => _items[watchId]?.quantity ?? 0;

  void addToCart(Watch watch) {
    if (_items.containsKey(watch.id)) {
      _items[watch.id]!.quantity++;
    } else {
      _items[watch.id] = CartItem(watch: watch);
    }
    notifyListeners();
  }

  void increaseQuantity(int watchId) {
    if (_items.containsKey(watchId)) {
      _items[watchId]!.quantity++;
      notifyListeners();
    }
  }

  void decreaseQuantity(int watchId) {
    if (!_items.containsKey(watchId)) return;
    if (_items[watchId]!.quantity <= 1) {
      _items.remove(watchId);
    } else {
      _items[watchId]!.quantity--;
    }
    notifyListeners();
  }

  void removeFromCart(int watchId) {
    _items.remove(watchId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
