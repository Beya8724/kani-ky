import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/menu_cart_provider.dart'; // Contains CartItemModel and cartProvider

class Cart extends ConsumerWidget {
  const Cart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the cart state
    final cartItems = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);

    // Calculate Subtotal
    final double subtotal = cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Your Cart",
          style: TextStyle(color: Color(0xFFD4A056), fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          // Clear Cart Button
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () {
                cartNotifier.clearCart();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Cart cleared!")),
                );
              },
            ),
        ],
      ),
      backgroundColor: Colors.black87,
      
      // Use Column and Expanded/SingleChildScrollView for structure
      body: Column(
        children: [
          Expanded(
            child: cartItems.isEmpty
                ? const Center(
                    child: Text(
                      "Your cart is empty. Add some delicious drinks!",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return _CartItemTile(item: item, cartNotifier: cartNotifier);
                    },
                  ),
          ),
          
          // --- Summary and Checkout Button (Sticky Footer) ---
          _buildSummaryFooter(context, subtotal, cartItems.isNotEmpty),
        ],
      ),
    );
  }

  Widget _buildSummaryFooter(BuildContext context, double subtotal, bool isCartNotEmpty) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Color(0xFFD4A056), width: 1.0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Subtotal:",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              Text(
                "₱${subtotal.toStringAsFixed(2)}",
                style: const TextStyle(
                  color: Color(0xFFD4A056),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4A056),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: isCartNotEmpty
                  ? () => Navigator.pushNamed(context, '/checkout')
                  : null, // Disable if cart is empty
              child: const Text("Proceed to Checkout", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

// Private widget for drawing individual cart items
class _CartItemTile extends StatelessWidget {
  final CartItemModel item;
  final CartNotifier cartNotifier;
  
  const _CartItemTile({required this.item, required this.cartNotifier});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      child: Card(
        color: Colors.black54,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              // Product Image Placeholder
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.product.imageUrl,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.local_cafe, 
                    size: 40, 
                    color: Color(0xFFD4A056)
                  ),
                ),
              ),
              const SizedBox(width: 10),
              
              // Name and Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      "₱${item.product.price.toStringAsFixed(2)} x ${item.quantity}",
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              // Quantity Controls
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, color: Colors.white70),
                    onPressed: () {
                      cartNotifier.updateQuantity(item, item.quantity - 1);
                    },
                  ),
                  Text(
                    item.quantity.toString(),
                    style: const TextStyle(color: Color(0xFFD4A056), fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.white70),
                    onPressed: () {
                      cartNotifier.updateQuantity(item, item.quantity + 1);
                    },
                  ),
                ],
              ),
              
              // Total Price for this item group
              SizedBox(
                width: 60,
                child: Text(
                  "₱${item.totalPrice.toStringAsFixed(2)}",
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: Color(0xFFD4A056), fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}