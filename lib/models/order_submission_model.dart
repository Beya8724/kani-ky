import '../providers/menu_cart_provider.dart';

class OrderSubmissionData {
  // Data passed from the checkout page
  final List<CartItemModel> cartItems;
  final double totalAmount;
  final String orderType; // 'pickup' or 'delivery'
  final String? deliveryAddress;
  final String? contactNumber;
  
  // Hardcoded for now, will be replaced with actual user ID from Supabase Auth
  final String userId = 'current_user_id'; 
  
  // Initial status for a new order
  final String status = 'Pending'; 

  OrderSubmissionData({
    required this.cartItems,
    required this.totalAmount,
    required this.orderType,
    this.deliveryAddress,
    this.contactNumber, required String status, required String paymentMethod,
  });

  get paymentMethod => null;
}