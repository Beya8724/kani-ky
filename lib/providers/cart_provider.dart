import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifier, StateNotifierProvider;

// --- STATE DEFINITION ---

class CartState {
  final List<dynamic> items; 
  final double totalPrice;

  CartState({required this.items, required this.totalPrice});

  CartState copyWith({
    List<dynamic>? items,
    double? totalPrice,
  }) {
    return CartState(
      items: items ?? this.items,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}

// --- NOTIFIER (LOGIC) ---

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(CartState(items: [], totalPrice: 0.0));

  // Required by Payment.dart
  void clearCart() {
    // Reset state to initial empty cart
    state = CartState(items: [], totalPrice: 0.0);
  }
  
  // Placeholder: Add your actual logic for adding/removing items here
}

// --- GLOBAL PROVIDER DEFINITION ---

final cartNotifierProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});