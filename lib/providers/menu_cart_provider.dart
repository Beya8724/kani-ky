// lib/providers/menu_cart_provider.dart


import 'package:flutter_riverpod/legacy.dart';
import '../models/product_model.dart'; 

// --- 1. MODEL: Represents one item in the cart (Product + Quantity) ---
// Note: We make the quantity final and use a copyWith method for immutability
class CartItemModel {
  final ProductModel product;
  final int quantity; // Made final for better immutability

  CartItemModel({required this.product, required this.quantity});

  // Method to create a new CartItemModel with updated properties
  CartItemModel copyWith({
    int? quantity,
  }) {
    return CartItemModel(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }

  // Getter for the total price of this item group
  // 💡 FIX: Removed null-aware operator '?? 0.0' as ProductModel.price is non-nullable.
  double get totalPrice => product.price * quantity; 
}


// --- 2. NOTIFIER: Manages the list of cart items (The Brains) ---
class CartNotifier extends StateNotifier<List<CartItemModel>> {
  CartNotifier() : super([]);

  // Add item logic (Handles existing item quantities)
  void addItem(ProductModel product, {int quantity = 1}) {
    final existingItemIndex = state.indexWhere((item) => item.product.id == product.id);

    if (existingItemIndex != -1) {
      // If item exists, create a NEW item with increased quantity
      final existingItem = state[existingItemIndex];
      final newQuantity = existingItem.quantity + quantity;
      
      // Create a new list where the old item is replaced by the new item
      state = [
        ...state.sublist(0, existingItemIndex), // items before
        existingItem.copyWith(quantity: newQuantity), // the updated new item
        ...state.sublist(existingItemIndex + 1), // items after
      ];
    } else {
      // If item is new, add it to a NEW list
      state = [...state, CartItemModel(product: product, quantity: quantity)];
    }
  }

  // Remove item logic
  void removeItem(CartItemModel itemToRemove) {
    state = state.where((item) => item.product.id != itemToRemove.product.id).toList();
  }

  // Update quantity logic
  void updateQuantity(CartItemModel item, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(item);
      return;
    }
    
    // Create a new list, replacing the old item with a new one containing the updated quantity
    state = [
      for (final cartItem in state)
        if (cartItem.product.id == item.product.id)
          cartItem.copyWith(quantity: newQuantity)
        else
          cartItem,
    ];
  }
  
  void clearCart() {
    state = [];
  }
}

// --- 3. PROVIDER: Global access point to the CartNotifier ---
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItemModel>>((ref) {
  return CartNotifier();
});