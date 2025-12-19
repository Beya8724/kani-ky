// lib/providers/menu_cart_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';

// Model for one cart item
class CartItemModel {
  final ProductModel product;
  final int quantity;

  CartItemModel({required this.product, required this.quantity});
}

// Cart state notifier
class CartNotifier extends StateNotifier<List<CartItemModel>> {
  CartNotifier() : super([]);

  void addItem(ProductModel product, int quantity) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      final existingItem = state[existingIndex];
      state = [
        ...state.sublist(0, existingIndex),
        CartItemModel(
          product: existingItem.product,
          quantity: existingItem.quantity + quantity,
        ),
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      state = [...state, CartItemModel(product: product, quantity: quantity)];
    }
  }

  void removeItem(CartItemModel itemToRemove) {
    state = state.where((item) => item.product.id != itemToRemove.product.id).toList();
  }

  void clearCart() {
    state = [];
  }
}

// Provider to access the cart
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItemModel>>(
  (ref) => CartNotifier(),
);
