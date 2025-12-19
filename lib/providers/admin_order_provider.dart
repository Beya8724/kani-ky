import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/order_history_model.dart';
import '../services/order_service.dart';

// Provide the OrderService instance
final orderServiceProvider = Provider((ref) => OrderService());

// StateNotifier to manage the list of ALL orders for the Admin Panel
class AdminOrderListNotifier extends StateNotifier<AsyncValue<List<OrderHistoryModel>>> {
  final OrderService _orderService;

  AdminOrderListNotifier(this._orderService) : super(const AsyncValue.loading()) {
    // Fetch orders immediately upon initialization
    fetchAllOrders();
  }

  Future<void> fetchAllOrders() async {
    // Prevent fetching if already loading to avoid spamming the database
    if (state.isLoading) return; 
    
    state = const AsyncValue.loading();
    try {
      final orders = await _orderService.fetchAllOrders();
      state = AsyncValue.data(orders);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    final oldOrders = state.value;
    if (oldOrders == null) return;

    // 1. Optimistic Update (updates UI instantly)
    final updatedOrders = oldOrders.map((order) {
      if (order.id == orderId) {
        return order.copyWith(status: newStatus); 
      }
      return order;
    }).toList();

    state = AsyncValue.data(updatedOrders);

    try {
      // 2. Commit to database
      await _orderService.updateOrderStatus(orderId, newStatus);
      
    } catch (e, stack) {
      // 3. Revert state on failure (revert UI)
      state = AsyncValue.error(e, stack);
      // Revert to old data and notify UI
      state = AsyncValue.data(oldOrders);
      // Optionally show a snackbar or refetch
      // await fetchAllOrders(); 
    }
  }
}

// The main provider that exposes the Admin order list
final adminOrderListProvider = StateNotifierProvider<AdminOrderListNotifier, AsyncValue<List<OrderHistoryModel>>>(
  (ref) {
    final orderService = ref.watch(orderServiceProvider);
    return AdminOrderListNotifier(orderService);
  },
);