import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/order_submission_model.dart'; 
import '../models/order_history_model.dart'; 

class OrderService {
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  // ===========================================
  //             1. USER-FACING METHODS
  // ===========================================

  // --- 1.1 SUBMIT NEW ORDER ---
  Future<int> submitOrder({required OrderSubmissionData orderData}) async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      throw Exception('User not authenticated. Please log in to place an order.');
    }

    try {
      // 1. Insert the Main Order Record (orders table)
      final newOrderRow = await _supabaseClient
          .from('orders')
          .insert({
            'user_id': userId,
            'total_amount': orderData.totalAmount,
            'status': orderData.status,
            'order_type': orderData.orderType,
            'delivery_address': orderData.deliveryAddress,
            'contact_number': orderData.contactNumber,
            'payment_method': orderData.paymentMethod, // Include payment method
          })
          .select('id') 
          .single();

      final newOrderId = newOrderRow['id'] as int;

      // 2. Prepare Order Items for Bulk Insertion
      final List<Map<String, dynamic>> itemsToInsert = orderData.cartItems.map((item) {
        // ASSUMPTION: item.product.id and item.product.price exist on CartItemModel
        return {
          'order_id': newOrderId,
          'product_id': item.product.id,
          'quantity': item.quantity,
          'unit_price': item.product.price, 
          'total_price': item.totalPrice,
        };
      }).toList();

      // 3. Insert Order Items in Bulk
      await _supabaseClient
          .from('order_items')
          .insert(itemsToInsert);

      return newOrderId; 

    } on PostgrestException catch (e) {
      throw Exception('Database Error: ${e.message}');
    } catch (e) {
      throw Exception('An unexpected error occurred while processing your order: $e');
    }
  }

  // --- 1.2 FETCH USER ORDER HISTORY ---
  Future<List<OrderHistoryModel>> fetchUserOrders() async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      return []; 
    }

    // Supabase RLS policies must allow this SELECT based on user_id
    final response = await _supabaseClient
        .from('orders')
        .select('''
            id, 
            total_amount, 
            status, 
            created_at,
            order_items (
                quantity,
                unit_price,
                product_id (name) 
            )
        ''')
        .eq('user_id', userId) 
        .order('created_at', ascending: false);

    final List<OrderHistoryModel> orders = (response as List)
        .map((item) => OrderHistoryModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return orders;
  }

  // ===========================================
  //             2. ADMIN-FACING METHODS
  // ===========================================

  // --- 2.1 ADMIN FETCH ALL ORDERS ---
  Future<List<OrderHistoryModel>> fetchAllOrders() async {
    // Supabase RLS policies must allow this SELECT for Admin roles
    final response = await _supabaseClient
        .from('orders')
        .select('''
            id, 
            total_amount, 
            status, 
            created_at,
            user_id, 
            profiles:user_id (full_name),    // Joins 'user_id' with 'profiles' table
            order_items (
                id,
                quantity,
                unit_price,
                product_id (name) 
            )
        ''')
        .order('created_at', ascending: false);

    final List<OrderHistoryModel> orders = (response as List)
        .map((item) => OrderHistoryModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return orders;
  }

  // --- 2.2 ADMIN UPDATE ORDER STATUS ---
  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    // Supabase RLS policies must allow this UPDATE for Admin roles
    await _supabaseClient
        .from('orders')
        .update({'status': newStatus})
        .eq('id', orderId);
  }
}