import 'package:flutter/material.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.product.price * item.quantity);

  double get shipping => _items.isEmpty ? 0.0 : 10.0;

  double get total => subtotal + shipping;

  bool get isEmpty => _items.isEmpty;

  void addItem(Product product, String size, String color) {
    final existing = _items.firstWhere(
      (i) =>
          i.product.id == product.id &&
          i.selectedSize == size &&
          i.selectedColor == color,
      orElse: () => CartItem(
        product: product,
        selectedSize: size,
        selectedColor: color,
        quantity: 0,
      ),
    );

    if (existing.quantity == 0) {
      _items.add(CartItem(
        product: product,
        selectedSize: size,
        selectedColor: color,
      ));
    } else {
      existing.quantity++;
    }
    notifyListeners();
  }

  void removeItem(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void increment(int index) {
    _items[index].quantity++;
    notifyListeners();
  }

  void decrement(int index) {
    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
