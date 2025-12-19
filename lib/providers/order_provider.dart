// lib/providers/order_provider.dart

import 'package:cafe_system_new/models/order_submission_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_history_model.dart';
import '../services/order_service.dart';

// Provider for the OrderService instance
final orderService = Provider((ref) => OrderService());

// AsyncNotifierProvider to manage the order history list
final orderListProvider = AsyncNotifierProvider<OrderListNotifier, List<OrderHistoryModel>>(() {
  return OrderListNotifier();
});

class OrderListNotifier extends AsyncNotifier<List<OrderHistoryModel>> {
  @override
  Future<List<OrderHistoryModel>> build() async {
    // Fetch initial list of orders
    final service = ref.read(orderService);
    return service.fetchUserOrders();
  }

  // Method to manually refresh the list (e.g., when the user opens the page)
  Future<void> refreshOrders() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => ref.read(orderService).fetchUserOrders());
  }

  Future<void> submitOrder(OrderSubmissionData orderData) async {}
}